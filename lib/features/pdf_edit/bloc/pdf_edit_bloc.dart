import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/pdf_edit/domain/pdf_annotation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:uuid/uuid.dart';

part 'pdf_edit_event.dart';
part 'pdf_edit_state.dart';

class PdfEditBloc extends Bloc<PdfEditEvent, PdfEditState> {
  PdfEditBloc({required PdfDocument document})
      : super(PdfEditState(document: document)) {
    on<PdfEditPageChanged>(_onPageChanged);
    on<PdfEditModeChanged>(_onModeChanged);
    on<PdfEditColorChanged>(_onColorChanged);
    on<PdfEditStrokeWidthChanged>(_onStrokeWidthChanged);
    on<PdfEditStrokeCompleted>(_onStrokeCompleted);
    on<PdfEditTextAdded>(_onTextAdded);
    on<PdfTextReplacementAdded>(_onTextReplacementAdded);
    on<PdfEditUndo>(_onUndo);
    on<PdfEditExecute>(_onExecute);
    on<PdfEditReset>(_onReset);
  }

  void _onPageChanged(PdfEditPageChanged event, Emitter<PdfEditState> emit) =>
      emit(state.copyWith(currentPage: event.page));

  void _onModeChanged(PdfEditModeChanged event, Emitter<PdfEditState> emit) =>
      emit(state.copyWith(mode: event.mode));

  void _onColorChanged(PdfEditColorChanged event, Emitter<PdfEditState> emit) =>
      emit(state.copyWith(selectedColorARGB: event.colorARGB));

  void _onStrokeWidthChanged(
    PdfEditStrokeWidthChanged event,
    Emitter<PdfEditState> emit,
  ) =>
      emit(state.copyWith(strokeWidth: event.width));

  void _onStrokeCompleted(
    PdfEditStrokeCompleted event,
    Emitter<PdfEditState> emit,
  ) {
    final stroke = PdfAnnotationStroke(
      pageNumber: event.pageNumber,
      colorARGB: state.selectedColorARGB,
      width: state.strokeWidth,
      normalizedPoints: List.unmodifiable(event.normalizedPoints),
    );
    emit(state.copyWith(
      strokes: [...state.strokes, stroke],
      history: [...state.history, PdfEditHistoryAction.stroke],
    ));
  }

  void _onTextAdded(PdfEditTextAdded event, Emitter<PdfEditState> emit) {
    final text = PdfAnnotationText(
      pageNumber: event.pageNumber,
      normalizedX: event.normalizedX,
      normalizedY: event.normalizedY,
      text: event.text,
      fontSize: event.fontSize,
      colorARGB: state.selectedColorARGB,
    );
    emit(state.copyWith(
      texts: [...state.texts, text],
      history: [...state.history, PdfEditHistoryAction.text],
    ));
  }

  void _onTextReplacementAdded(
    PdfTextReplacementAdded event,
    Emitter<PdfEditState> emit,
  ) {
    final rep = PdfTextReplacement(
      pageNumber: event.pageNumber,
      findText: event.findText,
      replaceText: event.replaceText,
      fontSize: event.fontSize,
      colorARGB: event.colorARGB,
      backgroundColorARGB: event.backgroundColorARGB,
      normalizedX: event.normalizedX,
      normalizedY: event.normalizedY,
      normalizedWidth: event.normalizedWidth,
      normalizedHeight: event.normalizedHeight,
      fontName: event.fontName,
      isBold: event.isBold,
      isItalic: event.isItalic,
    );
    emit(state.copyWith(
      replacements: [...state.replacements, rep],
      history: [...state.history, PdfEditHistoryAction.replacement],
    ));
  }

  void _onUndo(PdfEditUndo event, Emitter<PdfEditState> emit) {
    if (state.history.isEmpty) return;
    final last = state.history.last;
    final newHistory = state.history.sublist(0, state.history.length - 1);
    if (last == PdfEditHistoryAction.stroke) {
      emit(state.copyWith(
        strokes: state.strokes.sublist(0, state.strokes.length - 1),
        history: newHistory,
      ));
    } else if (last == PdfEditHistoryAction.text) {
      emit(state.copyWith(
        texts: state.texts.sublist(0, state.texts.length - 1),
        history: newHistory,
      ));
    } else {
      emit(state.copyWith(
        replacements: state.replacements.sublist(0, state.replacements.length - 1),
        history: newHistory,
      ));
    }
  }

  Future<void> _onExecute(
    PdfEditExecute event,
    Emitter<PdfEditState> emit,
  ) async {
    emit(state.copyWith(status: PdfEditStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.document.file.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_pdf',
        '${baseName}_edited_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputPath = state.document.file.path;
      final strokes = List<PdfAnnotationStroke>.unmodifiable(state.strokes);
      final texts = List<PdfAnnotationText>.unmodifiable(state.texts);
      final replacements = List<PdfTextReplacement>.unmodifiable(state.replacements);

      await Isolate.run(
        () => _applyAnnotationsIsolate(inputPath, outPath, strokes, texts, replacements),
      );

      emit(state.copyWith(
        status: PdfEditStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PdfEditStatus.failure,
        errorMessage: 'Failed to save: $e',
      ));
    }
  }

  void _onReset(PdfEditReset event, Emitter<PdfEditState> emit) =>
      emit(PdfEditState(document: state.document));
}

// ── Isolate-safe top-level function ──────────────────────────────────────────

void _applyAnnotationsIsolate(
  String inputPath,
  String outputPath,
  List<PdfAnnotationStroke> strokes,
  List<PdfAnnotationText> texts,
  List<PdfTextReplacement> replacements,
) {
  final bytes = File(inputPath).readAsBytesSync();
  final doc = sf.PdfDocument(inputBytes: bytes);

  // 1. In-place text replacements
  for (final replacement in replacements) {
    final extractor = sf.PdfTextExtractor(doc);

    if (replacement.normalizedX != null && replacement.normalizedY != null) {
      final pageIndex = (replacement.pageNumber > 0 ? replacement.pageNumber - 1 : 0)
          .clamp(0, doc.pages.count - 1);
      final page = doc.pages[pageIndex];
      final pageWidth = page.size.width;
      final pageHeight = page.size.height;

      final targetX = replacement.normalizedX! * pageWidth;
      final targetY = replacement.normalizedY! * pageHeight;
      final targetW = (replacement.normalizedWidth ?? 0.1) * pageWidth;
      final targetH = (replacement.normalizedHeight ?? 0.02) * pageHeight;

      // Detect original font family, size, and style
      sf.PdfFontFamily fontFamily = sf.PdfFontFamily.helvetica;
      sf.PdfFontStyle fontStyle = sf.PdfFontStyle.regular;
      double detectedFontSize = targetH > 4 ? targetH * 0.85 : 12.0;

      final pageLines = extractor.extractTextLines(
        startPageIndex: pageIndex,
        endPageIndex: pageIndex,
      );

      for (final line in pageLines) {
        bool foundInWord = false;
        for (final word in line.wordCollection) {
          final wordInflated = word.bounds.inflate(4);
          if (wordInflated.contains(Offset(targetX, targetY)) ||
              (replacement.findText.isNotEmpty && word.text.contains(replacement.findText))) {
            final fName = word.fontName.isNotEmpty ? word.fontName : line.fontName;
            if (fName.isNotEmpty) {
              fontFamily = _detectPdfFontFamily(fName);
            }
            if (word.fontSize > 0) {
              detectedFontSize = word.fontSize;
            } else if (line.fontSize > 0) {
              detectedFontSize = line.fontSize;
            }
            fontStyle = _detectPdfFontStyle(
              word.fontStyle.isNotEmpty ? word.fontStyle : line.fontStyle,
              fName,
            );
            foundInWord = true;
            break;
          }
        }
        if (foundInWord) break;

        final lineInflated = line.bounds.inflate(4);
        if (lineInflated.contains(Offset(targetX, targetY)) ||
            (replacement.findText.isNotEmpty && line.text.contains(replacement.findText))) {
          if (line.fontName.isNotEmpty) {
            fontFamily = _detectPdfFontFamily(line.fontName);
          }
          if (line.fontSize > 0) {
            detectedFontSize = line.fontSize;
          }
          fontStyle = _detectPdfFontStyle(line.fontStyle, line.fontName);
          break;
        }
      }

      if (replacement.fontName != null && replacement.fontName!.isNotEmpty) {
        fontFamily = _detectPdfFontFamily(replacement.fontName!);
      }
      if (replacement.isBold && replacement.isItalic) {
        fontStyle = sf.PdfFontStyle.bold;
      } else if (replacement.isBold) {
        fontStyle = sf.PdfFontStyle.bold;
      } else if (replacement.isItalic) {
        fontStyle = sf.PdfFontStyle.italic;
      }

      final bgA = (replacement.backgroundColorARGB >> 24) & 0xFF;
      final bgR = (replacement.backgroundColorARGB >> 16) & 0xFF;
      final bgG = (replacement.backgroundColorARGB >> 8) & 0xFF;
      final bgB = replacement.backgroundColorARGB & 0xFF;

      // Mask original text cleanly
      page.graphics.drawRectangle(
        brush: sf.PdfSolidBrush(sf.PdfColor(bgR, bgG, bgB, bgA)),
        bounds: Rect.fromLTWH(targetX - 0.5, targetY - 0.5, targetW + 1.0, targetH + 1.0),
      );

      // Draw replacement text if non-empty
      if (replacement.replaceText.isNotEmpty) {
        final textA = (replacement.colorARGB >> 24) & 0xFF;
        final textR = (replacement.colorARGB >> 16) & 0xFF;
        final textG = (replacement.colorARGB >> 8) & 0xFF;
        final textB = replacement.colorARGB & 0xFF;

        final fontSize = replacement.fontSize > 0 ? replacement.fontSize : detectedFontSize;
        final font = sf.PdfStandardFont(fontFamily, fontSize, style: fontStyle);
        final brush = sf.PdfSolidBrush(sf.PdfColor(textR, textG, textB, textA));

        final drawBounds = Rect.fromLTWH(
          targetX,
          targetY,
          pageWidth - targetX,
          math.max(targetH, fontSize * 1.5),
        );

        page.graphics.drawString(
          replacement.replaceText,
          font,
          brush: brush,
          bounds: drawBounds,
          format: sf.PdfStringFormat(
            alignment: sf.PdfTextAlignment.left,
            lineAlignment: sf.PdfVerticalAlignment.top,
          ),
        );
      }
    } else {
      // Find & replace across document by text search
      final matchedItems = extractor.findText(
        [replacement.findText],
        searchOption: sf.TextSearchOption.caseSensitive,
      );

      for (final match in matchedItems) {
        if (replacement.pageNumber != 0 && match.pageIndex != replacement.pageNumber - 1) {
          continue;
        }
        final page = doc.pages[match.pageIndex];

        final bgA = (replacement.backgroundColorARGB >> 24) & 0xFF;
        final bgR = (replacement.backgroundColorARGB >> 16) & 0xFF;
        final bgG = (replacement.backgroundColorARGB >> 8) & 0xFF;
        final bgB = replacement.backgroundColorARGB & 0xFF;

        page.graphics.drawRectangle(
          brush: sf.PdfSolidBrush(sf.PdfColor(bgR, bgG, bgB, bgA)),
          bounds: match.bounds,
        );

        if (replacement.replaceText.isNotEmpty) {
          final textA = (replacement.colorARGB >> 24) & 0xFF;
          final textR = (replacement.colorARGB >> 16) & 0xFF;
          final textG = (replacement.colorARGB >> 8) & 0xFF;
          final textB = replacement.colorARGB & 0xFF;

          sf.PdfFontFamily fontFamily = sf.PdfFontFamily.helvetica;
          sf.PdfFontStyle fontStyle = sf.PdfFontStyle.regular;
          double detectedFontSize = match.bounds.height > 4 ? match.bounds.height * 0.85 : 12.0;

          final pageLines = extractor.extractTextLines(
            startPageIndex: match.pageIndex,
            endPageIndex: match.pageIndex,
          );

          for (final line in pageLines) {
            if (line.text.contains(replacement.findText)) {
              if (line.fontName.isNotEmpty) {
                fontFamily = _detectPdfFontFamily(line.fontName);
              }
              if (line.fontSize > 0) {
                detectedFontSize = line.fontSize;
              }
              fontStyle = _detectPdfFontStyle(line.fontStyle, line.fontName);
              break;
            }
          }

          final fontSize = replacement.fontSize > 0 ? replacement.fontSize : detectedFontSize;
          final font = sf.PdfStandardFont(fontFamily, fontSize, style: fontStyle);
          final brush = sf.PdfSolidBrush(sf.PdfColor(textR, textG, textB, textA));

          final drawBounds = Rect.fromLTWH(
            match.bounds.left,
            match.bounds.top,
            page.size.width - match.bounds.left,
            math.max(match.bounds.height, fontSize * 1.5),
          );

          page.graphics.drawString(
            replacement.replaceText,
            font,
            brush: brush,
            bounds: drawBounds,
            format: sf.PdfStringFormat(
              alignment: sf.PdfTextAlignment.left,
              lineAlignment: sf.PdfVerticalAlignment.top,
            ),
          );
        }
      }
    }
  }

  // 2. Strokes and annotations
  for (int pageIndex = 0; pageIndex < doc.pages.count; pageIndex++) {
    final page = doc.pages[pageIndex];
    final pageWidth = page.size.width;
    final pageHeight = page.size.height;

    for (final stroke in strokes) {
      if (stroke.pageNumber != pageIndex + 1) continue;
      final pts = stroke.normalizedPoints;
      if (pts.length < 4) continue;

      final a = (stroke.colorARGB >> 24) & 0xFF;
      final r = (stroke.colorARGB >> 16) & 0xFF;
      final g = (stroke.colorARGB >> 8) & 0xFF;
      final b = stroke.colorARGB & 0xFF;

      final pen = sf.PdfPen(
        sf.PdfColor(r, g, b, a),
        width: stroke.width,
        lineCap: sf.PdfLineCap.round,
        lineJoin: sf.PdfLineJoin.round,
      );

      for (int i = 0; i < pts.length - 3; i += 2) {
        page.graphics.drawLine(
          pen,
          Offset(pts[i] * pageWidth, pts[i + 1] * pageHeight),
          Offset(pts[i + 2] * pageWidth, pts[i + 3] * pageHeight),
        );
      }
    }

    for (final text in texts) {
      if (text.pageNumber != pageIndex + 1) continue;

      final a = (text.colorARGB >> 24) & 0xFF;
      final r = (text.colorARGB >> 16) & 0xFF;
      final g = (text.colorARGB >> 8) & 0xFF;
      final b = text.colorARGB & 0xFF;

      final font = sf.PdfStandardFont(sf.PdfFontFamily.helvetica, text.fontSize);
      final brush = sf.PdfSolidBrush(sf.PdfColor(r, g, b, a));

      final x = text.normalizedX * pageWidth;
      final y = text.normalizedY * pageHeight;

      page.graphics.drawString(
        text.text,
        font,
        brush: brush,
        bounds: Rect.fromLTWH(x, y, pageWidth - x, text.fontSize * 3),
      );
    }
  }

  final saved = doc.saveSync();
  doc.dispose();
  File(outputPath).writeAsBytesSync(saved);
}

sf.PdfFontFamily _detectPdfFontFamily(String fontName) {
  final name = fontName.toLowerCase();
  if (name.contains('courier') || name.contains('mono') || name.contains('code') || name.contains('consolas')) {
    return sf.PdfFontFamily.courier;
  }
  if (name.contains('times') || name.contains('serif') || name.contains('roman') || name.contains('georgia')) {
    return sf.PdfFontFamily.timesRoman;
  }
  if (name.contains('symbol')) {
    return sf.PdfFontFamily.symbol;
  }
  if (name.contains('zapf') || name.contains('dingbats')) {
    return sf.PdfFontFamily.zapfDingbats;
  }
  return sf.PdfFontFamily.helvetica;
}

sf.PdfFontStyle _detectPdfFontStyle(List<sf.PdfFontStyle> styles, String fontName) {
  final name = fontName.toLowerCase();
  final isBold = styles.contains(sf.PdfFontStyle.bold) ||
      name.contains('bold') ||
      name.contains('-b') ||
      name.endsWith('b') ||
      name.contains('black') ||
      name.contains('heavy');
  final isItalic = styles.contains(sf.PdfFontStyle.italic) ||
      name.contains('italic') ||
      name.contains('oblique') ||
      name.contains('-i') ||
      name.endsWith('i');

  if (isBold) {
    return sf.PdfFontStyle.bold;
  }
  if (isItalic) {
    return sf.PdfFontStyle.italic;
  }
  return sf.PdfFontStyle.regular;
}
