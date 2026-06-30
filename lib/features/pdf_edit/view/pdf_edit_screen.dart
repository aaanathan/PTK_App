import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/pdf_edit/bloc/pdf_edit_bloc.dart';
import 'package:ptk_app/features/pdf_edit/domain/pdf_annotation.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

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
            onDone: () => Navigator.of(context).pop(),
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

class _PdfEditBodyState extends State<_PdfEditBody> {
  Future<void> _onCanvasTap(double nx, double ny) async {
    final text = await _showTextInputSheet();
    if (text != null && text.isNotEmpty && mounted) {
      context.read<PdfEditBloc>().add(PdfEditTextAdded(
            pageNumber: context.read<PdfEditBloc>().state.currentPage,
            normalizedX: nx,
            normalizedY: ny,
            text: text,
            fontSize: 16.0,
          ));
    }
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
            Expanded(
              child: SingleChildScrollView(
                child: _DrawingCanvas(
                  pageNumber: state.currentPage,
                  filePath: state.document.file.path,
                  strokes: pageStrokes,
                  texts: pageTexts,
                  mode: state.mode,
                  colorARGB: state.selectedColorARGB,
                  strokeWidth: state.strokeWidth,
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
            _BottomToolbar(state: state),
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
    required this.mode,
    required this.colorARGB,
    required this.strokeWidth,
    required this.onStrokeComplete,
    required this.onTap,
  });

  final int pageNumber;
  final String filePath;
  final List<PdfAnnotationStroke> strokes;
  final List<PdfAnnotationText> texts;
  final PdfEditMode mode;
  final int colorARGB;
  final double strokeWidth;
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
                    strokes: widget.strokes,
                    texts: widget.texts,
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
    required this.strokes,
    required this.texts,
    required this.currentStroke,
    required this.colorARGB,
    required this.strokeWidth,
    required this.canvasSize,
  });

  final List<PdfAnnotationStroke> strokes;
  final List<PdfAnnotationText> texts;
  final List<Offset> currentStroke;
  final int colorARGB;
  final double strokeWidth;
  final Size canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _drawStroke(canvas, s);
    }
    for (final t in texts) {
      _drawText(canvas, t);
    }
    _drawCurrentStroke(canvas);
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

    final tp = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: ui.TextDirection.ltr,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    )
      ..pushStyle(ui.TextStyle(
        color: color,
        fontSize: 13,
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
  const _BottomToolbar({required this.state});
  final PdfEditState state;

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
                  label: 'Text',
                  selected: state.mode == PdfEditMode.text,
                  onTap: () => context
                      .read<PdfEditBloc>()
                      .add(const PdfEditModeChanged(PdfEditMode.text)),
                ),
                const Spacer(),
                ..._palette.map(
                  (c) => GestureDetector(
                    onTap: () => context
                        .read<PdfEditBloc>()
                        .add(PdfEditColorChanged(c)),
                    child: Container(
                      width: 26,
                      height: 26,
                      margin: const EdgeInsets.only(left: 5),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
              size: 16,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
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
