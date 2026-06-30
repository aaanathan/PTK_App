import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/features/signatures/bloc/signatures_bloc.dart';
import 'package:ptk_app/features/signatures/bloc/signatures_event.dart';
import 'package:ptk_app/features/signatures/bloc/signatures_state.dart';
import 'package:ptk_app/features/signatures/domain/signature_model.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class SignaturesScreen extends StatelessWidget {
  const SignaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignaturesBloc()..add(const SignaturesLoad()),
      child: const _SignaturesView(),
    );
  }
}

class _SignaturesView extends StatelessWidget {
  const _SignaturesView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignaturesBloc, SignaturesState>(
      listener: (context, state) {
        if (state.status == SignaturesStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Signed Document from PrivacyToolKit',
            onDone: () => context.read<SignaturesBloc>().add(const SignaturesReset()),
          );
        } else if (state.status == SignaturesStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Operation failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Document Signatures'),
        ),
        body: BlocBuilder<SignaturesBloc, SignaturesState>(
          builder: (context, state) {
            if (state.status == SignaturesStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Signing document offline…'),
                  ],
                ),
              );
            }

            if (state.hasInput) {
              return _WorkspaceView(state: state);
            }

            return _DashboardView(state: state);
          },
        ),
      ),
    );
  }
}

// ── Dashboard View (Manage Signatures) ────────────────────────────────────────

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.state});
  final SignaturesState state;

  void _openDrawingPad(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => BlocProvider.value(
        value: context.read<SignaturesBloc>(),
        child: const _DrawingPadDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saved Signatures',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Keep multiple signatures stored securely on-device to quickly sign docs.',
            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),

          // Signatures List
          Expanded(
            child: state.savedSignatures.isEmpty
                ? _buildEmptyState(context)
                : _buildSignaturesGrid(context),
          ),

          const SizedBox(height: 16),
          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.read<SignaturesBloc>().add(const SignaturesImportImage()),
                  icon: const Icon(Icons.add_photo_alternate_rounded),
                  label: const Text('Import Image'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openDrawingPad(context),
                  icon: const Icon(Icons.draw_rounded),
                  label: const Text('Draw Signature'),
                ),
              ),
            ],
          ),
          const Divider(height: 40),

          // Document Picker Dropzone
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            child: InkWell(
              onTap: () => context.read<SignaturesBloc>().add(const SignaturesFilePicked()),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.picture_as_pdf_rounded, size: 48, color: colorScheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        'Select Document to Sign',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Supports PDF, JPEG, PNG and WebP files',
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () =>
                            context.read<SignaturesBloc>().add(const SignaturesFilePicked()),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('Choose File'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.draw_rounded, size: 48, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            'No saved signatures yet',
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Draw one or import an image below.',
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSignaturesGrid(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: state.savedSignatures.length,
      itemBuilder: (context, index) {
        final sig = state.savedSignatures[index];
        return _SignatureCard(
          signature: sig,
          onDelete: () {
            context.read<SignaturesBloc>().add(SignaturesDelete(sig.id));
          },
        );
      },
    );
  }
}

// ── Signature Grid Card ──────────────────────────────────────────────────────

class _SignatureCard extends StatelessWidget {
  const _SignatureCard({required this.signature, required this.onDelete});
  final SignatureModel signature;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Checkerboard transparency background
          const Positioned.fill(
            child: CustomPaint(
              painter: _CheckerboardPainter(squareSize: 6.0),
            ),
          ),
          // Signature Preview
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.file(
                File(signature.filePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Delete Button overlay
          Positioned(
            top: 2,
            right: 2,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.errorContainer,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(Icons.delete_forever_rounded, size: 14, color: colorScheme.onErrorContainer),
                onPressed: onDelete,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Checkerboard Painter ──────────────────────────────────────────────────────

class _CheckerboardPainter extends CustomPainter {
  const _CheckerboardPainter({this.squareSize = 8.0});
  final double squareSize;

  @override
  void paint(Canvas canvas, Size size) {
    final paintLight = Paint()..color = Colors.white;
    final paintDark = Paint()..color = const Color(0xFFEEEEEE);

    for (double y = 0; y < size.height; y += squareSize) {
      final isYEven = (y / squareSize).round() % 2 == 0;
      for (double x = 0; x < size.width; x += squareSize) {
        final isXEven = (x / squareSize).round() % 2 == 0;
        final useLight = isYEven ? isXEven : !isXEven;
        canvas.drawRect(
          Rect.fromLTWH(x, y, squareSize, squareSize),
          useLight ? paintLight : paintDark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerboardPainter oldDelegate) => false;
}

// ── Drawing Pad Dialog ────────────────────────────────────────────────────────

class _DrawingPadDialog extends StatefulWidget {
  const _DrawingPadDialog();

  @override
  State<_DrawingPadDialog> createState() => _DrawingPadDialogState();
}

class _DrawingPadDialogState extends State<_DrawingPadDialog> {
  final List<Offset?> _points = [];
  final _boundaryKey = GlobalKey();

  Future<void> _saveDrawing() async {
    if (_points.isEmpty) return;

    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      if (!mounted) return;
      context.read<SignaturesBloc>().add(SignaturesSaveDrawing(pngBytes));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save drawing: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: const Text('Draw Signature'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 320,
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RepaintBoundary(
                key: _boundaryKey,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _points.add(details.localPosition);
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _points.add(details.localPosition);
                    });
                  },
                  onPanEnd: (details) {
                    setState(() {
                      _points.add(null);
                    });
                  },
                  child: CustomPaint(
                    painter: _SignatureDrawPainter(_points),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Draw with your finger/stylus on the canvas above',
            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => setState(_points.clear),
          child: const Text('Clear'),
        ),
        FilledButton(
          onPressed: _points.isEmpty ? null : _saveDrawing,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _SignatureDrawPainter extends CustomPainter {
  const _SignatureDrawPainter(this.points);
  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignatureDrawPainter oldDelegate) => true;
}

// ── Workspace View (Apply Signature to Document) ──────────────────────────────

class _WorkspaceView extends StatefulWidget {
  const _WorkspaceView({required this.state});
  final SignaturesState state;

  @override
  State<_WorkspaceView> createState() => _WorkspaceViewState();
}

class _WorkspaceViewState extends State<_WorkspaceView> {
  pdfx.PdfDocument? _pdfDocument;
  pdfx.PdfPageImage? _pdfPageImage;
  bool _loadingPdf = false;
  Size? _imageSize;
  bool _loadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadDocumentContent();
  }

  @override
  void didUpdateWidget(_WorkspaceView old) {
    super.didUpdateWidget(old);
    if (old.state.inputFile?.path != widget.state.inputFile?.path ||
        old.state.currentPage != widget.state.currentPage) {
      _loadDocumentContent();
    }
  }

  @override
  void dispose() {
    _pdfDocument?.close();
    super.dispose();
  }

  Future<void> _loadDocumentContent() async {
    final file = widget.state.inputFile;
    if (file == null) return;

    if (widget.state.isPdf) {
      setState(() => _loadingPdf = true);
      try {
        await _pdfDocument?.close();
        final doc = await pdfx.PdfDocument.openFile(file.path);
        _pdfDocument = doc;
        final page = await doc.getPage(widget.state.currentPage);
        final pageImg = await page.render(
          width: page.width * 1.5,
          height: page.height * 1.5,
          format: pdfx.PdfPageImageFormat.png,
        );
        await page.close();
        setState(() {
          _pdfPageImage = pageImg;
          _loadingPdf = false;
        });
      } catch (_) {
        setState(() => _loadingPdf = false);
      }
    } else {
      setState(() => _loadingImage = true);
      try {
        final bytes = await file.readAsBytes();
        final decoded = await decodeImageFromList(bytes);
        setState(() {
          _imageSize = Size(decoded.width.toDouble(), decoded.height.toDouble());
          _loadingImage = false;
        });
      } catch (_) {
        setState(() => _loadingImage = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final documentName = widget.state.inputFile!.path.split('/').last;

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.read<SignaturesBloc>().add(const SignaturesReset()),
              ),
              Expanded(
                child: Text(
                  documentName,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (widget.state.isPdf)
                Text(
                  'Page ${widget.state.currentPage} of ${widget.state.pageCount}',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                )
              else if (_imageSize != null)
                Text(
                  '${_imageSize!.width.round()}×${_imageSize!.height.round()} px',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ),

        // Document Viewer Stack Workspace
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Center(
                  child: _buildDocumentWorkspace(),
                ),
              ),
            ),
          ),
        ),

        // Bottom Configuration
        _SignatureSelectionBar(state: widget.state),
      ],
    );
  }

  Widget _buildDocumentWorkspace() {
    if (widget.state.isPdf) {
      if (_loadingPdf || _pdfPageImage == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = w * ((_pdfPageImage!.height ?? 1) / (_pdfPageImage!.width ?? 1));
          return _WorkspaceCanvas(
            canvasSize: Size(w, h),
            state: widget.state,
            child: Image.memory(
              _pdfPageImage!.bytes,
              width: w,
              height: h,
              fit: BoxFit.fill,
            ),
          );
        },
      );
    } else {
      if (_loadingImage || _imageSize == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = w * (_imageSize!.height / _imageSize!.width);
          return _WorkspaceCanvas(
            canvasSize: Size(w, h),
            state: widget.state,
            child: Image.file(
              widget.state.inputFile!,
              width: w,
              height: h,
              fit: BoxFit.fill,
            ),
          );
        },
      );
    }
  }
}

// ── Workspace Canvas Container ────────────────────────────────────────────────

class _WorkspaceCanvas extends StatelessWidget {
  const _WorkspaceCanvas({
    required this.canvasSize,
    required this.state,
    required this.child,
  });

  final Size canvasSize;
  final SignaturesState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: canvasSize.width,
      height: canvasSize.height,
      child: Stack(
        children: [
          child,
          if (state.selectedSignature != null)
            Positioned(
              left: state.overlayX * canvasSize.width,
              top: state.overlayY * canvasSize.height,
              width: state.overlayW * canvasSize.width,
              height: state.overlayH * canvasSize.height,
              child: _DraggableOverlay(
                state: state,
                canvasSize: canvasSize,
              ),
            ),
        ],
      ),
    );
  }
}

class _DraggableOverlay extends StatelessWidget {
  const _DraggableOverlay({required this.state, required this.canvasSize});
  final SignaturesState state;
  final Size canvasSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onPanUpdate: (details) {
        final newX = state.overlayX + details.delta.dx / canvasSize.width;
        final newY = state.overlayY + details.delta.dy / canvasSize.height;
        context.read<SignaturesBloc>().add(
              SignaturesUpdateOverlayPosition(
                x: newX,
                y: newY,
                width: state.overlayW,
                height: state.overlayH,
              ),
            );
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: colorScheme.primary,
                width: 1.5,
              ),
            ),
            child: Image.file(
              File(state.selectedSignature!.filePath),
              fit: BoxFit.fill,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // Resize handle (bottom right)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                final newW = state.overlayW + details.delta.dx / canvasSize.width;
                final newH = state.overlayH + details.delta.dy / canvasSize.height;
                context.read<SignaturesBloc>().add(
                      SignaturesUpdateOverlayPosition(
                        x: state.overlayX,
                        y: state.overlayY,
                        width: newW,
                        height: newH,
                      ),
                    );
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.open_in_full_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Signature Selection & Controls Bar ────────────────────────────────────────

class _SignatureSelectionBar extends StatelessWidget {
  const _SignatureSelectionBar({required this.state});
  final SignaturesState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.isPdf) ...[
              // Page Navigator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: state.currentPage > 1
                        ? () => context
                            .read<SignaturesBloc>()
                            .add(SignaturesPageChanged(state.currentPage - 1))
                        : null,
                  ),
                  Text(
                    'Page ${state.currentPage} / ${state.pageCount}',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: state.currentPage < state.pageCount
                        ? () => context
                            .read<SignaturesBloc>()
                            .add(SignaturesPageChanged(state.currentPage + 1))
                        : null,
                  ),
                ],
              ),
              const Divider(height: 12),
            ],

            Text(
              'Select Signature to Apply',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),

            // Horizontal Saved Signatures Row
            SizedBox(
              height: 72,
              child: state.savedSignatures.isEmpty
                  ? Center(
                      child: Text(
                        'No saved signatures found. Draw one first!',
                        style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.savedSignatures.length,
                      itemBuilder: (context, index) {
                        final sig = state.savedSignatures[index];
                        final isSelected = state.selectedSignatureId == sig.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: InkWell(
                            onTap: () {
                              context.read<SignaturesBloc>().add(
                                    SignaturesSelectSignature(
                                      isSelected ? null : sig.id,
                                    ),
                                  );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 90,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                                border: Border.all(
                                  color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Stack(
                                children: [
                                  const Positioned.fill(
                                    child: CustomPaint(
                                      painter: _CheckerboardPainter(squareSize: 4.0),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: Image.file(
                                        File(sig.filePath),
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),

            // Burn Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.selectedSignatureId == null
                    ? null
                    : () {
                        context.read<SignaturesBloc>().add(const SignaturesApplyExecute());
                      },
                icon: const Icon(Icons.draw_rounded),
                label: const Text('Apply Signature & Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
