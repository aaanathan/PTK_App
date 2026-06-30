import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart' as pdfx;

enum PreviewType { pdf, image }

class PreviewSheet extends StatefulWidget {
  const PreviewSheet({
    required this.originalFile,
    required this.previewFile,
    required this.type,
    super.key,
  });

  final File originalFile;
  final File previewFile;
  final PreviewType type;

  static Future<void> show(
    BuildContext context, {
    required File originalFile,
    required File previewFile,
    required PreviewType type,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PreviewSheet(
        originalFile: originalFile,
        previewFile: previewFile,
        type: type,
      ),
    );
  }

  @override
  State<PreviewSheet> createState() => _PreviewSheetState();
}

class _PreviewSheetState extends State<PreviewSheet> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Uint8List? _originalPdfBytes;
  Uint8List? _previewPdfBytes;
  bool _loadingPdf = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.type == PreviewType.pdf) {
      _loadPdfPreviews();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPdfPreviews() async {
    if (!mounted) return;
    setState(() {
      _loadingPdf = true;
      _errorMsg = null;
    });

    try {
      final origBytes = await _renderPdfPage(widget.originalFile.path);
      final prevBytes = await _renderPdfPage(widget.previewFile.path);
      if (mounted) {
        setState(() {
          _originalPdfBytes = origBytes;
          _previewPdfBytes = prevBytes;
          _loadingPdf = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = 'Failed to render PDF preview: $e';
          _loadingPdf = false;
        });
      }
    }
  }

  Future<Uint8List> _renderPdfPage(String path) async {
    final doc = await pdfx.PdfDocument.openFile(path);
    if (doc.pagesCount == 0) {
      throw Exception('PDF is empty');
    }
    final page = await doc.getPage(1);
    final pageImage = await page.render(
      width: page.width * 1.5,
      height: page.height * 1.5,
      format: pdfx.PdfPageImageFormat.png,
    );
    await page.close();
    await doc.close();
    if (pageImage == null) throw Exception('Page rendering returned null');
    return pageImage.bytes;
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final origSize = widget.originalFile.existsSync() ? widget.originalFile.lengthSync() : 0;
    final prevSize = widget.previewFile.existsSync() ? widget.previewFile.lengthSync() : 0;
    final sizeReductionPercent = origSize > 0
        ? (((origSize - prevSize) / origSize) * 100).round()
        : 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.visibility_rounded, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      'Preview Changes',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Size Comparison Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Card(
                  color: colorScheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Original Size',
                              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatSize(origSize),
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Container(height: 24, width: 1, color: colorScheme.outlineVariant),
                        Column(
                          children: [
                            Text(
                              'New Size',
                              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatSize(prevSize),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: prevSize < origSize ? const Color(0xFF059669) : null,
                              ),
                            ),
                          ],
                        ),
                        if (sizeReductionPercent > 0) ...[
                          Container(height: 24, width: 1, color: colorScheme.outlineVariant),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '-$sizeReductionPercent%',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF065F46),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // TabBar for comparison
              TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: 'Original'),
                  Tab(text: 'Preview (Modified)'),
                ],
              ),
              Expanded(
                child: Container(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPreviewItem(isOriginal: true),
                      _buildPreviewItem(isOriginal: false),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Settings'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewItem({required bool isOriginal}) {
    if (widget.type == PreviewType.pdf) {
      if (_loadingPdf) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Rendering preview page…'),
            ],
          ),
        );
      }
      if (_errorMsg != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMsg!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      final bytes = isOriginal ? _originalPdfBytes : _previewPdfBytes;
      if (bytes == null) {
        return const Center(child: Text('No preview available'));
      }
      return InteractiveViewer(
        maxScale: 4.0,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Image.memory(bytes),
            ),
          ),
        ),
      );
    } else {
      // Image type
      final file = isOriginal ? widget.originalFile : widget.previewFile;
      if (!file.existsSync()) {
        return const Center(child: Text('No preview available'));
      }
      return InteractiveViewer(
        maxScale: 4.0,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: _CheckerboardPainter(),
                      ),
                    ),
                    Image.file(file),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
  }
}

class _CheckerboardPainter extends CustomPainter {
  const _CheckerboardPainter();
  static const double squareSize = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paintLight = Paint()..color = Colors.white;
    final paintDark = Paint()..color = const Color(0xFFE0E0E0);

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
