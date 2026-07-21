import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/pdf_edit/bloc/pdf_edit_bloc.dart';
import 'package:ptk_app/features/pdf_edit/domain/pdf_annotation.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

class PdfEditScreen extends StatelessWidget {
  const PdfEditScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfEditBloc(document: document),
      child: const _PdfEditView(),
    );
  }
}

class _PdfEditView extends StatelessWidget {
  const _PdfEditView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfEditBloc, PdfEditState>(
      listener: (context, state) {
        if (state.status == PdfEditStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Annotated PDF from PrivacyToolKit',
          );
        } else if (state.status == PdfEditStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Save failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: BlocBuilder<PdfEditBloc, PdfEditState>(
        builder: (context, state) {
          if (state.status == PdfEditStatus.processing) {
            return Scaffold(
              appBar: AppBar(title: const Text('Annotate PDF')),
              body: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Applying annotations…'),
                  ],
                ),
              ),
            );
          }
          return Scaffold(
            appBar: AppBar(
              title: Text(state.document.name, overflow: TextOverflow.ellipsis),
              actions: [
                if (state.history.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.undo_rounded),
                    tooltip: 'Undo',
                    onPressed: () =>
                        context.read<PdfEditBloc>().add(const PdfEditUndo()),
                  ),
                if (state.hasEdits)
                  IconButton(
                    icon: const Icon(Icons.save_rounded),
                    tooltip: 'Save annotated PDF',
                    onPressed: () =>
                        context.read<PdfEditBloc>().add(const PdfEditExecute()),
                  ),
              ],
            ),
            body: const _PdfEditBody(),
          );
        },
      ),
    );
  }
}

// ── Body ─────────────────────────────────────────────────────────────────────

class _PdfEditBody extends StatefulWidget {
  const _PdfEditBody();

  @override
  State<_PdfEditBody> createState() => _PdfEditBodyState();
}

class TappedTextDetails {
  const TappedTextDetails({
    required this.text,
    required this.normalizedX,
    required this.normalizedY,
    required this.normalizedWidth,
    required this.normalizedHeight,
    this.fontName = '',
    this.fontSize = 0.0,
    this.isBold = false,
    this.isItalic = false,
  });

  final String text;
  final double normalizedX;
  final double normalizedY;
  final double normalizedWidth;
  final double normalizedHeight;
  final String fontName;
  final double fontSize;
  final bool isBold;
  final bool isItalic;
}

class ActiveInlineEdit {
  ActiveInlineEdit({
    required this.findText,
    required this.initialText,
    required this.normalizedX,
    required this.normalizedY,
    required this.normalizedWidth,
    required this.normalizedHeight,
    required this.isExistingText,
  });

  final String findText;
  final String initialText;
  final double normalizedX;
  final double normalizedY;
  final double normalizedWidth;
  final double normalizedHeight;
  final bool isExistingText;
}

class _PdfEditBodyState extends State<_PdfEditBody> {
  ActiveInlineEdit? _activeInlineEdit;

  Future<void> _onCanvasTap(double nx, double ny) async {
    final docState = context.read<PdfEditBloc>().state;

    final tappedDetails = await _findTextAtNormalizedPoint(
      docState.document.file.path,
      docState.currentPage,
      nx,
      ny,
    );

    if (!mounted) return;

    final details = tappedDetails ??
        TappedTextDetails(
          text: '',
          normalizedX: nx,
          normalizedY: ny,
          normalizedWidth: 0.2,
          normalizedHeight: 0.03,
        );

    setState(() {
      _activeInlineEdit = ActiveInlineEdit(
        findText: details.text,
        initialText: details.text,
        normalizedX: details.normalizedX,
        normalizedY: details.normalizedY,
        normalizedWidth: details.normalizedWidth,
        normalizedHeight: details.normalizedHeight,
        isExistingText: tappedDetails != null,
      );
    });

    final isExisting = tappedDetails != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LiveTextEditSheet(
        tappedDetails: details,
        isExistingText: isExisting,
        onChanged: ({
          required String text,
          required double fontSize,
          required bool isBold,
          required bool isItalic,
          required String fontName,
          required int colorARGB,
        }) {
          final bloc = context.read<PdfEditBloc>();
          if (isExisting) {
            bloc.add(PdfTextReplacementAdded(
              pageNumber: bloc.state.currentPage,
              findText: details.text,
              replaceText: text,
              fontSize: fontSize,
              colorARGB: colorARGB,
              normalizedX: details.normalizedX,
              normalizedY: details.normalizedY,
              normalizedWidth: details.normalizedWidth,
              normalizedHeight: details.normalizedHeight,
              fontName: fontName,
              isBold: isBold,
              isItalic: isItalic,
            ));
          } else {
            if (text.isNotEmpty) {
              bloc.add(PdfEditTextAdded(
                pageNumber: bloc.state.currentPage,
                normalizedX: details.normalizedX,
                normalizedY: details.normalizedY,
                text: text,
                fontSize: fontSize > 0 ? fontSize : 16.0,
              ));
            }
          }
        },
      ),
    ).whenComplete(() {
      if (mounted) {
        setState(() {
          _activeInlineEdit = null;
        });
      }
    });
  }

  String _cleanFontName(String raw) {
    String clean = raw;
    if (clean.contains('+')) {
      clean = clean.split('+').last;
    }
    return clean.trim();
  }

  Future<TappedTextDetails?> _findTextAtNormalizedPoint(
    String filePath,
    int pageNumber,
    double nx,
    double ny,
  ) async {
    try {
      final bytes = await File(filePath).readAsBytes();
      final doc = sf.PdfDocument(inputBytes: bytes);
      if (pageNumber > doc.pages.count) {
        doc.dispose();
        return null;
      }

      final page = doc.pages[pageNumber - 1];
      final pageWidth = page.size.width;
      final pageHeight = page.size.height;

      final targetX = nx * pageWidth;
      final targetY = ny * pageHeight;

      final extractor = sf.PdfTextExtractor(doc);
      final lines = extractor.extractTextLines(
        startPageIndex: pageNumber - 1,
        endPageIndex: pageNumber - 1,
      );

      TappedTextDetails? details;
      double minDistance = double.infinity;
      TappedTextDetails? nearestDetails;

      for (final line in lines) {
        for (final word in line.wordCollection) {
          final fName = _cleanFontName(word.fontName.isNotEmpty ? word.fontName : line.fontName);
          final fSize = word.fontSize > 0 ? word.fontSize : (line.fontSize > 0 ? line.fontSize : word.bounds.height * 0.85);
          final styles = word.fontStyle.isNotEmpty ? word.fontStyle : line.fontStyle;
          final isB = styles.contains(sf.PdfFontStyle.bold) ||
              fName.toLowerCase().contains('bold') ||
              fName.toLowerCase().contains('-b') ||
              fName.toLowerCase().contains('black') ||
              fName.toLowerCase().contains('heavy');
          final isI = styles.contains(sf.PdfFontStyle.italic) ||
              fName.toLowerCase().contains('italic') ||
              fName.toLowerCase().contains('oblique') ||
              fName.toLowerCase().contains('-i');

          final inflated = word.bounds.inflate(6);
          if (inflated.contains(Offset(targetX, targetY))) {
            details = TappedTextDetails(
              text: word.text.trim(),
              normalizedX: word.bounds.left / pageWidth,
              normalizedY: word.bounds.top / pageHeight,
              normalizedWidth: word.bounds.width / pageWidth,
              normalizedHeight: word.bounds.height / pageHeight,
              fontName: fName,
              fontSize: fSize,
              isBold: isB,
              isItalic: isI,
            );
            break;
          }

          // Calculate distance to word center for nearby fallback
          final center = word.bounds.center;
          final dist = (center - Offset(targetX, targetY)).distance;
          if (dist < minDistance) {
            minDistance = dist;
            nearestDetails = TappedTextDetails(
              text: '',
              normalizedX: nx,
              normalizedY: ny,
              normalizedWidth: 0.2,
              normalizedHeight: 0.03,
              fontName: fName,
              fontSize: fSize,
              isBold: isB,
              isItalic: isI,
            );
          }
        }
        if (details != null) break;

        final fName = _cleanFontName(line.fontName);
        final fSize = line.fontSize > 0 ? line.fontSize : line.bounds.height * 0.85;
        final isB = line.fontStyle.contains(sf.PdfFontStyle.bold) ||
            fName.toLowerCase().contains('bold') ||
            fName.toLowerCase().contains('-b') ||
            fName.toLowerCase().contains('black');
        final isI = line.fontStyle.contains(sf.PdfFontStyle.italic) ||
            fName.toLowerCase().contains('italic') ||
            fName.toLowerCase().contains('oblique') ||
            fName.toLowerCase().contains('-i');

        final lineInflated = line.bounds.inflate(6);
        if (lineInflated.contains(Offset(targetX, targetY))) {
          details = TappedTextDetails(
            text: line.text.trim(),
            normalizedX: line.bounds.left / pageWidth,
            normalizedY: line.bounds.top / pageHeight,
            normalizedWidth: line.bounds.width / pageWidth,
            normalizedHeight: line.bounds.height / pageHeight,
            fontName: fName,
            fontSize: fSize,
            isBold: isB,
            isItalic: isI,
          );
          break;
        }

        // Distance to line center as well
        final center = line.bounds.center;
        final dist = (center - Offset(targetX, targetY)).distance;
        if (dist < minDistance) {
          minDistance = dist;
          nearestDetails = TappedTextDetails(
            text: '',
            normalizedX: nx,
            normalizedY: ny,
            normalizedWidth: 0.2,
            normalizedHeight: 0.03,
            fontName: fName,
            fontSize: fSize,
            isBold: isB,
            isItalic: isI,
          );
        }
      }

      doc.dispose();

      if (details != null && details.text.isNotEmpty) {
        return details;
      }

      // If no direct word hit, return nearest details if within 250 pt distance
      if (nearestDetails != null && minDistance < 250.0) {
        return nearestDetails;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  void _showFindReplaceSheet({TappedTextDetails? tappedDetails}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<PdfEditBloc>(),
        child: _FindReplaceSheet(
          currentPage: context.read<PdfEditBloc>().state.currentPage,
          tappedDetails: tappedDetails,
        ),
      ),
    );
  }

  Future<String?> _showTextInputSheet() {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _TextInputSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PdfEditBloc, PdfEditState>(
      builder: (context, state) {
        final pageStrokes = state.strokes
            .where((s) => s.pageNumber == state.currentPage)
            .toList();
        final pageTexts = state.texts
            .where((t) => t.pageNumber == state.currentPage)
            .toList();

        return Column(
          children: [
            if (state.replacements.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Row(
                  children: [
                    Icon(Icons.find_replace_rounded,
                        size: 18,
                        color: Theme.of(context).colorScheme.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${state.replacements.length} in-place text replacement(s) ready',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                      ),
                    ),
                    InkWell(
                      onTap: _showFindReplaceSheet,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text(
                          'Add More',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                child: _DrawingCanvas(
                  pageNumber: state.currentPage,
                  filePath: state.document.file.path,
                  strokes: pageStrokes,
                  texts: pageTexts,
                  replacements: state.replacements,
                  mode: state.mode,
                  colorARGB: state.selectedColorARGB,
                  strokeWidth: state.strokeWidth,
                  activeInlineEdit: _activeInlineEdit,
                  onStrokeComplete: (points) =>
                      context.read<PdfEditBloc>().add(PdfEditStrokeCompleted(
                            pageNumber: state.currentPage,
                            normalizedPoints: points,
                          )),
                  onTap: _onCanvasTap,
                ),
              ),
            ),
            _PageNavigator(state: state),
            _BottomToolbar(
              state: state,
              onOpenReplaceSheet: _showFindReplaceSheet,
            ),
          ],
        );
      },
    );
  }
}

// ── Drawing canvas ────────────────────────────────────────────────────────────

class _DrawingCanvas extends StatefulWidget {
  const _DrawingCanvas({
    required this.pageNumber,
    required this.filePath,
    required this.strokes,
    required this.texts,
    required this.replacements,
    required this.mode,
    required this.colorARGB,
    required this.strokeWidth,
    required this.activeInlineEdit,
    required this.onStrokeComplete,
    required this.onTap,
  });

  final int pageNumber;
  final String filePath;
  final List<PdfAnnotationStroke> strokes;
  final List<PdfAnnotationText> texts;
  final List<PdfTextReplacement> replacements;
  final PdfEditMode mode;
  final int colorARGB;
  final double strokeWidth;
  final ActiveInlineEdit? activeInlineEdit;
  final void Function(List<double> normalizedPoints) onStrokeComplete;
  final void Function(double nx, double ny) onTap;

  @override
  State<_DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<_DrawingCanvas> {
  Future<_PageRenderResult>? _renderFuture;
  int? _renderedPage;
  final List<Offset> _currentStroke = [];
  Size? _canvasSize;

  void _refresh() {
    if (_renderedPage == widget.pageNumber) return;
    _renderedPage = widget.pageNumber;
    _renderFuture = _renderPage();
  }

  Future<_PageRenderResult> _renderPage() async {
    final doc = await pdfx.PdfDocument.openFile(widget.filePath);
    try {
      final page = await doc.getPage(widget.pageNumber);
      try {
        final img = await page.render(
          width: page.width * 2,
          height: page.height * 2,
          format: pdfx.PdfPageImageFormat.png,
        );
        final bytes = img!.bytes;
        return _PageRenderResult(
          imageBytes: bytes,
          pageWidth: page.width,
          pageHeight: page.height,
        );
      } finally {
        await page.close();
      }
    } finally {
      await doc.close();
    }
  }

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void didUpdateWidget(_DrawingCanvas old) {
    super.didUpdateWidget(old);
    if (old.pageNumber != widget.pageNumber) {
      _currentStroke.clear();
      setState(_refresh);
    }
  }

  void _onPanStart(DragStartDetails d) {
    _currentStroke
      ..clear()
      ..add(d.localPosition);
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails d) {
    _currentStroke.add(d.localPosition);
    setState(() {});
  }

  void _onPanEnd(DragEndDetails d) {
    if (_currentStroke.length >= 2 && _canvasSize != null) {
      final s = _canvasSize!;
      final pts = _currentStroke
          .expand((p) => [p.dx / s.width, p.dy / s.height])
          .toList();
      widget.onStrokeComplete(pts);
    }
    _currentStroke.clear();
    setState(() {});
  }

  void _onTapUp(TapUpDetails d) {
    if (_canvasSize != null) {
      final s = _canvasSize!;
      widget.onTap(d.localPosition.dx / s.width, d.localPosition.dy / s.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final w = constraints.maxWidth;

      return FutureBuilder<_PageRenderResult>(
        future: _renderFuture,
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return SizedBox(
              width: w,
              height: w * 1.414,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final res = snap.data!;
          final h = w * (res.pageHeight / res.pageWidth);
          _canvasSize = Size(w, h);

          return SizedBox(
            width: w,
            height: h,
            child: Stack(
              children: [
                Image.memory(
                  res.imageBytes,
                  width: w,
                  height: h,
                  fit: BoxFit.fill,
                ),
                CustomPaint(
                  size: Size(w, h),
                  painter: _AnnotationPainter(
                    pageNumber: widget.pageNumber,
                    strokes: widget.strokes,
                    texts: widget.texts,
                    replacements: widget.replacements,
                    currentStroke: List.of(_currentStroke),
                    colorARGB: widget.colorARGB,
                    strokeWidth: widget.strokeWidth,
                    canvasSize: Size(w, h),
                  ),
                ),
                if (widget.mode == PdfEditMode.draw)
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: SizedBox(width: w, height: h),
                  )
                else
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: _onTapUp,
                    child: SizedBox(width: w, height: h),
                  ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _PageRenderResult {
  const _PageRenderResult({
    required this.imageBytes,
    required this.pageWidth,
    required this.pageHeight,
  });
  final Uint8List imageBytes;
  final double pageWidth;
  final double pageHeight;
}

// ── Annotation painter ────────────────────────────────────────────────────────

class _AnnotationPainter extends CustomPainter {
  const _AnnotationPainter({
    required this.pageNumber,
    required this.strokes,
    required this.texts,
    required this.replacements,
    required this.currentStroke,
    required this.colorARGB,
    required this.strokeWidth,
    required this.canvasSize,
  });

  final int pageNumber;
  final List<PdfAnnotationStroke> strokes;
  final List<PdfAnnotationText> texts;
  final List<PdfTextReplacement> replacements;
  final List<Offset> currentStroke;
  final int colorARGB;
  final double strokeWidth;
  final Size canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in replacements) {
      if (r.pageNumber == 0 || r.pageNumber == pageNumber) {
        _drawReplacement(canvas, r);
      }
    }
    for (final s in strokes) {
      _drawStroke(canvas, s);
    }
    for (final t in texts) {
      _drawText(canvas, t);
    }
    _drawCurrentStroke(canvas);
  }

  void _drawReplacement(Canvas canvas, PdfTextReplacement r) {
    if (r.normalizedX == null ||
        r.normalizedY == null ||
        r.normalizedWidth == null ||
        r.normalizedHeight == null) {
      return;
    }

    final x = r.normalizedX! * canvasSize.width;
    final y = r.normalizedY! * canvasSize.height;
    final w = r.normalizedWidth! * canvasSize.width;
    final h = r.normalizedHeight! * canvasSize.height;

    final maskRect = Rect.fromLTWH(x - 1, y - 1, w + 2, h + 2);

    // Mask original text instantly on canvas
    canvas.drawRect(
      maskRect,
      Paint()
        ..color = Color(r.backgroundColorARGB)
        ..style = PaintingStyle.fill,
    );

    // Draw live replacement text
    final color = Color(r.colorARGB);
    final fontWeight = r.isBold ? FontWeight.bold : FontWeight.normal;
    final fontStyle = r.isItalic ? FontStyle.italic : FontStyle.normal;

    String? fontFamily;
    if (r.fontName != null && r.fontName!.isNotEmpty) {
      final fn = r.fontName!.toLowerCase();
      if (fn.contains('courier') || fn.contains('mono') || fn.contains('code') || fn.contains('fixed')) {
        fontFamily = 'monospace';
      } else if (fn.contains('times') || fn.contains('serif') || fn.contains('roman') || fn.contains('georgia')) {
        fontFamily = 'serif';
      } else {
        fontFamily = 'sans-serif';
      }
    }

    final fontSize = r.fontSize > 0
        ? r.fontSize
        : ((h > 4 ? h * 0.85 : 13.0).clamp(8.0, 72.0));

    final tp = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: ui.TextDirection.ltr,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        fontFamily: fontFamily,
      ),
    )
      ..pushStyle(ui.TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        fontFamily: fontFamily,
      ))
      ..addText(r.replaceText);

    final paragraph = tp.build()
      ..layout(ui.ParagraphConstraints(width: canvasSize.width - x));

    canvas.drawParagraph(paragraph, Offset(x, y));
  }

  void _drawStroke(Canvas canvas, PdfAnnotationStroke stroke) {
    final pts = stroke.normalizedPoints;
    if (pts.length < 4) return;

    final paint = Paint()
      ..color = Color(stroke.colorARGB)
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(pts[0] * canvasSize.width, pts[1] * canvasSize.height);
    for (int i = 2; i < pts.length - 1; i += 2) {
      path.lineTo(pts[i] * canvasSize.width, pts[i + 1] * canvasSize.height);
    }
    canvas.drawPath(path, paint);
  }

  void _drawText(Canvas canvas, PdfAnnotationText text) {
    final x = text.normalizedX * canvasSize.width;
    final y = text.normalizedY * canvasSize.height;
    final color = Color(text.colorARGB);
    final fontSize = text.fontSize > 0 ? text.fontSize : 14.0;

    final tp = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: ui.TextDirection.ltr,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
      ),
    )
      ..pushStyle(ui.TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        shadows: [
          const ui.Shadow(color: Colors.white, blurRadius: 3),
        ],
      ))
      ..addText(text.text);

    final paragraph = tp.build()
      ..layout(ui.ParagraphConstraints(width: canvasSize.width - x));

    final bgRect = Rect.fromLTWH(
      x - 4,
      y - 4,
      paragraph.maxIntrinsicWidth + 8,
      paragraph.height + 8,
    );

    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(bgRect, const Radius.circular(4)),
        Paint()..color = color.withValues(alpha: 0.15),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(bgRect, const Radius.circular(4)),
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawParagraph(paragraph, Offset(x, y));
  }

  void _drawCurrentStroke(Canvas canvas) {
    if (currentStroke.length < 2) return;

    final paint = Paint()
      ..color = Color(colorARGB)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(currentStroke[0].dx, currentStroke[0].dy);
    for (int i = 1; i < currentStroke.length; i++) {
      path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AnnotationPainter old) =>
      old.strokes != strokes ||
      old.texts != texts ||
      old.replacements != replacements ||
      old.currentStroke != currentStroke ||
      old.colorARGB != colorARGB ||
      old.strokeWidth != strokeWidth;
}

// ── Page navigator ────────────────────────────────────────────────────────────

class _PageNavigator extends StatelessWidget {
  const _PageNavigator({required this.state});
  final PdfEditState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasEditsOnPage =
        state.strokes.any((s) => s.pageNumber == state.currentPage) ||
            state.texts.any((t) => t.pageNumber == state.currentPage);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: state.currentPage > 1
                ? () => context
                    .read<PdfEditBloc>()
                    .add(PdfEditPageChanged(state.currentPage - 1))
                : null,
          ),
          Row(
            children: [
              if (hasEditsOnPage)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: Color(state.selectedColorARGB),
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                'Page ${state.currentPage} / ${state.document.pageCount}',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: state.currentPage < state.document.pageCount
                ? () => context
                    .read<PdfEditBloc>()
                    .add(PdfEditPageChanged(state.currentPage + 1))
                : null,
          ),
        ],
      ),
    );
  }
}

// ── Bottom toolbar ────────────────────────────────────────────────────────────

class _BottomToolbar extends StatelessWidget {
  const _BottomToolbar({
    required this.state,
    required this.onOpenReplaceSheet,
  });

  final PdfEditState state;
  final VoidCallback onOpenReplaceSheet;

  static const _palette = [
    0xFF000000,
    0xFF1E3A8A,
    0xFFDC2626,
    0xFF059669,
    0xFFD97706,
    0xFFFFFFFF,
  ];

  static const _widths = [2.0, 4.0, 8.0];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _ModeChip(
                  icon: Icons.edit_rounded,
                  label: 'Draw',
                  selected: state.mode == PdfEditMode.draw,
                  onTap: () => context
                      .read<PdfEditBloc>()
                      .add(const PdfEditModeChanged(PdfEditMode.draw)),
                ),
                const SizedBox(width: 8),
                _ModeChip(
                  icon: Icons.text_fields_rounded,
                  label: 'Add Text',
                  selected: state.mode == PdfEditMode.text,
                  onTap: () => context
                      .read<PdfEditBloc>()
                      .add(const PdfEditModeChanged(PdfEditMode.text)),
                ),
                const SizedBox(width: 8),
                _ModeChip(
                  icon: Icons.find_replace_rounded,
                  label: 'Replace',
                  selected: state.mode == PdfEditMode.replaceText,
                  onTap: () {
                    context
                        .read<PdfEditBloc>()
                        .add(const PdfEditModeChanged(PdfEditMode.replaceText));
                    onOpenReplaceSheet();
                  },
                ),
                const Spacer(),
                ..._palette.map(
                  (c) => GestureDetector(
                    onTap: () => context
                        .read<PdfEditBloc>()
                        .add(PdfEditColorChanged(c)),
                    child: Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: state.selectedColorARGB == c
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          width: state.selectedColorARGB == c ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (state.mode == PdfEditMode.draw) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Width',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(width: 10),
                  ..._widths.map(
                    (w) => GestureDetector(
                      onTap: () => context
                          .read<PdfEditBloc>()
                          .add(PdfEditStrokeWidthChanged(w)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 48,
                        height: 32,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: state.strokeWidth == w
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: state.strokeWidth == w
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            height: (w / 2).clamp(1.0, 6.0),
                            width: 32,
                            decoration: BoxDecoration(
                              color: state.strokeWidth == w
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? cs.primary : cs.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── In-Place Find & Replace sheet ──────────────────────────────────────────────

class _FindReplaceSheet extends StatefulWidget {
  const _FindReplaceSheet({
    required this.currentPage,
    this.tappedDetails,
  });
  final int currentPage;
  final TappedTextDetails? tappedDetails;

  @override
  State<_FindReplaceSheet> createState() => _FindReplaceSheetState();
}

class _FindReplaceSheetState extends State<_FindReplaceSheet> {
  late final TextEditingController _findController;
  final _replaceController = TextEditingController();
  bool _allPages = true;

  @override
  void initState() {
    super.initState();
    _findController = TextEditingController(text: widget.tappedDetails?.text ?? '');
  }

  @override
  void dispose() {
    _findController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  void _submit() {
    final find = _findController.text.trim();
    final replace = _replaceController.text;
    if (find.isNotEmpty) {
      context.read<PdfEditBloc>().add(
            PdfTextReplacementAdded(
              pageNumber: _allPages ? 0 : widget.currentPage,
              findText: find,
              replaceText: replace,
              fontSize: 0, // auto size
              colorARGB: context.read<PdfEditBloc>().state.selectedColorARGB,
              normalizedX: widget.tappedDetails?.normalizedX,
              normalizedY: widget.tappedDetails?.normalizedY,
              normalizedWidth: widget.tappedDetails?.normalizedWidth,
              normalizedHeight: widget.tappedDetails?.normalizedHeight,
            ),
          );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasTappedText = widget.tappedDetails != null && widget.tappedDetails!.text.isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.find_replace_rounded,
                    color: colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Edit / Replace Text in PDF',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          if (hasTappedText) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app_rounded, size: 14, color: colorScheme.onSecondaryContainer),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Selected text from tap: "${widget.tappedDetails?.text}"',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _findController,
            autofocus: !hasTappedText,
            decoration: InputDecoration(
              labelText: 'Text to Find / Update',
              hintText: 'Enter exact text existing in PDF…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _replaceController,
            autofocus: hasTappedText,
            decoration: InputDecoration(
              labelText: 'New Text',
              hintText: 'Enter replacement text…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Apply across all pages'),
            subtitle: Text(_allPages
                ? 'Replaces across entire document'
                : 'Replaces on Page ${widget.currentPage} only'),
            value: _allPages,
            onChanged: (val) => setState(() => _allPages = val),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Apply Edit'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Text input sheet ──────────────────────────────────────────────────────────

class _TextInputSheet extends StatefulWidget {
  const _TextInputSheet();

  @override
  State<_TextInputSheet> createState() => _TextInputSheetState();
}

class _TextInputSheetState extends State<_TextInputSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    Icon(Icons.text_fields_rounded, color: colorScheme.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Text',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              hintText: 'Enter annotation text…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());
}

// ── Live Text Edit Bottom Sheet ────────────────────────────────────────────────

typedef LiveTextEditCallback = void Function({
  required String text,
  required double fontSize,
  required bool isBold,
  required bool isItalic,
  required String fontName,
  required int colorARGB,
});

class _LiveTextEditSheet extends StatefulWidget {
  const _LiveTextEditSheet({
    required this.tappedDetails,
    required this.isExistingText,
    required this.onChanged,
  });

  final TappedTextDetails tappedDetails;
  final bool isExistingText;
  final LiveTextEditCallback onChanged;

  @override
  State<_LiveTextEditSheet> createState() => _LiveTextEditSheetState();
}

class _LiveTextEditSheetState extends State<_LiveTextEditSheet> {
  late final TextEditingController _controller;
  late double _fontSize;
  late bool _isBold;
  late bool _isItalic;
  late String _fontFamily;
  late int _colorARGB;

  static const List<int> _colorPalette = [
    0xFF000000, // Black
    0xFF37474F, // Dark Slate
    0xFF1565C0, // Deep Blue
    0xFFC62828, // Red
    0xFF2E7D32, // Green
    0xFF6A1B9A, // Purple
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.tappedDetails.text);
    _fontSize = (widget.tappedDetails.fontSize > 0)
        ? widget.tappedDetails.fontSize.clamp(8.0, 72.0)
        : 14.0;
    _isBold = widget.tappedDetails.isBold;
    _isItalic = widget.tappedDetails.isItalic;

    final fn = widget.tappedDetails.fontName.toLowerCase();
    if (fn.contains('courier') || fn.contains('mono') || fn.contains('code')) {
      _fontFamily = 'Courier';
    } else if (fn.contains('times') || fn.contains('serif') || fn.contains('roman')) {
      _fontFamily = 'Times New Roman';
    } else {
      _fontFamily = 'Helvetica';
    }

    _colorARGB = 0xFF000000;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _notifyChange() {
    widget.onChanged(
      text: _controller.text,
      fontSize: _fontSize,
      isBold: _isBold,
      isItalic: _isItalic,
      fontName: _fontFamily,
      colorARGB: _colorARGB,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: bottomInset + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.isExistingText
                    ? Icons.edit_note_rounded
                    : Icons.text_fields_rounded,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.isExistingText ? 'Edit Selected Text' : 'Add Text to PDF',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(
              fontSize: _fontSize.clamp(12.0, 24.0),
              fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
              fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
              color: Color(_colorARGB),
            ),
            decoration: InputDecoration(
              labelText: widget.isExistingText ? 'Replacement Content' : 'Text Content',
              hintText: widget.isExistingText
                  ? 'Type new text or clear to delete…'
                  : 'Type text to add…',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _controller.clear();
                        _notifyChange();
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (val) {
              _notifyChange();
              setState(() {});
            },
            onSubmitted: (_) => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 12),

          // ── Formatting controls bar ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Bold Button
                  IconButton.filledTonal(
                    onPressed: () {
                      setState(() => _isBold = !_isBold);
                      _notifyChange();
                    },
                    icon: const Text('B', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    isSelected: _isBold,
                    style: IconButton.styleFrom(
                      backgroundColor: _isBold ? colorScheme.primaryContainer : null,
                      foregroundColor: _isBold ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: 'Bold',
                  ),
                  const SizedBox(width: 4),

                  // Italic Button
                  IconButton.filledTonal(
                    onPressed: () {
                      setState(() => _isItalic = !_isItalic);
                      _notifyChange();
                    },
                    icon: const Text('I', style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.bold, fontSize: 16)),
                    isSelected: _isItalic,
                    style: IconButton.styleFrom(
                      backgroundColor: _isItalic ? colorScheme.primaryContainer : null,
                      foregroundColor: _isItalic ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: 'Italic',
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(height: 20, child: VerticalDivider(width: 1)),
                  const SizedBox(width: 8),

                  // Font Size - / +
                  IconButton(
                    icon: const Icon(Icons.remove_rounded, size: 18),
                    onPressed: () {
                      if (_fontSize > 8) {
                        setState(() => _fontSize -= 1);
                        _notifyChange();
                      }
                    },
                    tooltip: 'Decrease font size',
                  ),
                  Text(
                    '${_fontSize.round()} pt',
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_rounded, size: 18),
                    onPressed: () {
                      if (_fontSize < 72) {
                        setState(() => _fontSize += 1);
                        _notifyChange();
                      }
                    },
                    tooltip: 'Increase font size',
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(height: 20, child: VerticalDivider(width: 1)),
                  const SizedBox(width: 8),

                  // Font Family Selector
                  DropdownButton<String>(
                    value: _fontFamily,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Helvetica', child: Text('Sans-Serif')),
                      DropdownMenuItem(value: 'Times New Roman', child: Text('Serif')),
                      DropdownMenuItem(value: 'Courier', child: Text('Monospace')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _fontFamily = val);
                        _notifyChange();
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(height: 20, child: VerticalDivider(width: 1)),
                  const SizedBox(width: 8),

                  // Color Picker Swatches
                  ..._colorPalette.map((c) {
                    final selected = _colorARGB == c;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _colorARGB = c);
                        _notifyChange();
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? colorScheme.primary : Colors.grey.shade400,
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (widget.isExistingText) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _controller.clear();
                      _notifyChange();
                      Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.delete_outline_rounded,
                        color: colorScheme.error, size: 18),
                    label: Text('Delete Text',
                        style: TextStyle(color: colorScheme.error)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colorScheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Done'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
