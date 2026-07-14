import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:video_player/video_player.dart';

enum PreviewType { pdf, image, audio, video }

class PreviewSheet extends StatefulWidget {
  const PreviewSheet({
    required this.previewFile,
    required this.type,
    this.originalFile,
    super.key,
  });

  final File? originalFile;
  final File previewFile;
  final PreviewType type;

  static Future<void> show(
    BuildContext context, {
    required File previewFile,
    required PreviewType type,
    File? originalFile,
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
    final hasOriginal = widget.originalFile != null;
    _tabController = TabController(length: hasOriginal ? 2 : 1, vsync: this);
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
      final origBytes = widget.originalFile != null 
          ? await _renderPdfPage(widget.originalFile!.path)
          : null;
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

    final hasOriginal = widget.originalFile != null;
    final origSize = hasOriginal && widget.originalFile!.existsSync() ? widget.originalFile!.lengthSync() : 0;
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
                    child: hasOriginal
                        ? Row(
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
                          )
                        : Center(
                            child: Column(
                              children: [
                                Text(
                                  'File Size',
                                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatSize(prevSize),
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // TabBar for comparison if original exists
              if (hasOriginal) ...[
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
              ] else ...[
                Expanded(
                  child: Container(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    child: _buildPreviewItem(isOriginal: false),
                  ),
                ),
              ],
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
    final file = isOriginal ? widget.originalFile : widget.previewFile;
    if (file == null || !file.existsSync()) {
      return const Center(child: Text('No preview available'));
    }

    if (widget.type == PreviewType.audio) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _AudioPreviewPlayer(file: file),
        ),
      );
    } else if (widget.type == PreviewType.video) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _VideoPreviewPlayer(file: file),
        ),
      );
    }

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

String _formatDuration(Duration d) {
  final hours = d.inHours;
  final mins = d.inMinutes % 60;
  final secs = d.inSeconds % 60;
  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

class _AudioPreviewPlayer extends StatefulWidget {
  const _AudioPreviewPlayer({required this.file});
  final File file;

  @override
  State<_AudioPreviewPlayer> createState() => _AudioPreviewPlayerState();
}

class _AudioPreviewPlayerState extends State<_AudioPreviewPlayer> {
  late final ap.AudioPlayer _player;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = ap.AudioPlayer();
    _player.setSource(ap.DeviceFileSource(widget.file.path));
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == ap.PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.audiotrack_rounded,
                size: 48,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.file.path.split('/').last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Slider(
              value: _position.inMilliseconds.toDouble().clamp(0.0, _duration.inMilliseconds.toDouble()),
              min: 0.0,
              max: _duration.inMilliseconds.toDouble() > 0.0 ? _duration.inMilliseconds.toDouble() : 1.0,
              activeColor: colorScheme.primary,
              inactiveColor: colorScheme.primary.withValues(alpha: 0.2),
              onChanged: (val) {
                _player.seek(Duration(milliseconds: val.toInt()));
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(_position), style: theme.textTheme.bodySmall),
                  Text(_formatDuration(_duration), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 32,
              backgroundColor: colorScheme.primary,
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: colorScheme.onPrimary,
                  size: 32,
                ),
                onPressed: () {
                  if (_isPlaying) {
                    _player.pause();
                  } else {
                    _player.resume();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoPreviewPlayer extends StatefulWidget {
  const _VideoPreviewPlayer({required this.file});
  final File file;

  @override
  State<_VideoPreviewPlayer> createState() => _VideoPreviewPlayerState();
}

class _VideoPreviewPlayerState extends State<_VideoPreviewPlayer> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _initialized = true;
          });
        }
      });
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing video player…'),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPlaying = _controller.value.isPlaying;

    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _showControls = !_showControls;
                });
              },
              child: VideoPlayer(_controller),
            ),
            if (_showControls) ...[
              AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(
                            widget.file.path.split('/').last,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      // Play Button
                      Center(
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white.withValues(alpha: 0.8),
                          child: IconButton(
                            icon: Icon(
                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.black,
                              size: 28,
                            ),
                            onPressed: () {
                              setState(() {
                                isPlaying ? _controller.pause() : _controller.play();
                              });
                            },
                          ),
                        ),
                      ),
                      // Progress Bar
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            colors: VideoProgressColors(
                              playedColor: colorScheme.primary,
                              bufferedColor: colorScheme.primary.withValues(alpha: 0.2),
                              backgroundColor: Colors.white24,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(_controller.value.position),
                                  style: const TextStyle(color: Colors.white, fontSize: 10),
                                ),
                                Text(
                                  _formatDuration(_controller.value.duration),
                                  style: const TextStyle(color: Colors.white, fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
