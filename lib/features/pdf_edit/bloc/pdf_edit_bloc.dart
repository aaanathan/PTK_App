import 'dart:io';
import 'dart:isolate';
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

  void _onUndo(PdfEditUndo event, Emitter<PdfEditState> emit) {
    if (state.history.isEmpty) return;
    final last = state.history.last;
    final newHistory = state.history.sublist(0, state.history.length - 1);
    if (last == PdfEditHistoryAction.stroke) {
      emit(state.copyWith(
        strokes: state.strokes.sublist(0, state.strokes.length - 1),
        history: newHistory,
      ));
    } else {
      emit(state.copyWith(
        texts: state.texts.sublist(0, state.texts.length - 1),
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

      await Isolate.run(
        () => _applyAnnotationsIsolate(inputPath, outPath, strokes, texts),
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
) {
  final bytes = File(inputPath).readAsBytesSync();
  final doc = sf.PdfDocument(inputBytes: bytes);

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
