import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_crop_bloc.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageCropScreen extends StatelessWidget {
  const ImageCropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageCropBloc(),
      child: const _ImageCropView(),
    );
  }
}

class _ImageCropView extends StatelessWidget {
  const _ImageCropView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageCropBloc, ImageCropState>(
      listener: (context, state) {
        if (state.status == ImageCropStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Cropped Image from PrivacyToolKit',
            onDone: () => context.read<ImageCropBloc>().add(const ImageCropReset()),
          );
        } else if (state.status == ImageCropStatus.previewSuccess && state.previewFile != null) {
          PreviewSheet.show(
            context,
            originalFile: state.inputFile!,
            previewFile: state.previewFile!,
            type: PreviewType.image,
          );
        } else if (state.status == ImageCropStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Cropping failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Crop Image')),
        body: BlocBuilder<ImageCropBloc, ImageCropState>(
          builder: (context, state) {
            if (state.status == ImageCropStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Processing image…'),
                  ],
                ),
              );
            }

            if (!state.hasInput) {
              return const _PickImageBody();
            }

            return _CropWorkspace(state: state);
          },
        ),
      ),
    );
  }
}

class _PickImageBody extends StatelessWidget {
  const _PickImageBody();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              child: InkWell(
                onTap: () => context.read<ImageCropBloc>().add(const ImageCropFilePicked()),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.crop_rounded,
                        size: 64,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Image to Crop',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Supports JPEG, PNG, WebP, BMP, GIF, TIFF, ICO',
                        style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () =>
                            context.read<ImageCropBloc>().add(const ImageCropFilePicked()),
                        icon: const Icon(Icons.add_photo_alternate_rounded),
                        label: const Text('Pick Image'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropWorkspace extends StatefulWidget {
  const _CropWorkspace({required this.state});
  final ImageCropState state;

  @override
  State<_CropWorkspace> createState() => _CropWorkspaceState();
}

class _CropWorkspaceState extends State<_CropWorkspace> {
  double? _aspectRatio; // null = free
  String _aspectLabel = 'Free';

  // Display coordinates
  double _imageLeft = 0;
  double _imageTop = 0;
  double _displayWidth = 0;
  double _displayHeight = 0;

  double _cropLeft = 0;
  double _cropTop = 0;
  double _cropWidth = 0;
  double _cropHeight = 0;

  bool _initialized = false;

  void _initializeCropRegion(double maxWidth, double maxHeight) {
    if (_initialized) return;

    final origW = widget.state.originalWidth?.toDouble() ?? 300;
    final origH = widget.state.originalHeight?.toDouble() ?? 300;
    final imageRatio = origW / origH;

    // BoxFit.contain math
    _displayWidth = maxWidth;
    _displayHeight = maxHeight;
    if (_displayWidth / _displayHeight > imageRatio) {
      _displayWidth = _displayHeight * imageRatio;
    } else {
      _displayHeight = _displayWidth / imageRatio;
    }

    _imageLeft = (maxWidth - _displayWidth) / 2;
    _imageTop = (maxHeight - _displayHeight) / 2;

    // Initial crop is 80% size
    _cropWidth = _displayWidth * 0.8;
    _cropHeight = _displayHeight * 0.8;

    if (_aspectRatio != null) {
      if (_cropWidth / _cropHeight > _aspectRatio!) {
        _cropWidth = _cropHeight * _aspectRatio!;
      } else {
        _cropHeight = _cropWidth / _aspectRatio!;
      }
    }

    _cropLeft = _imageLeft + (_displayWidth - _cropWidth) / 2;
    _cropTop = _imageTop + (_displayHeight - _cropHeight) / 2;

    _initialized = true;
  }

  void _setAspectRatio(double? ratio, String label) {
    setState(() {
      _aspectRatio = ratio;
      _aspectLabel = label;

      if (ratio != null) {
        // Recalculate crop bounds preserving center
        final centerX = _cropLeft + _cropWidth / 2;
        final centerY = _cropTop + _cropHeight / 2;

        if (_cropWidth / _cropHeight > ratio) {
          _cropWidth = _cropHeight * ratio;
        } else {
          _cropHeight = _cropWidth / ratio;
        }

        // Clamp crop bounds if they exceed container dimensions
        if (_cropWidth > _displayWidth) {
          _cropWidth = _displayWidth;
          _cropHeight = _cropWidth / ratio;
        }
        if (_cropHeight > _displayHeight) {
          _cropHeight = _displayHeight;
          _cropWidth = _cropHeight * ratio;
        }

        _cropLeft = (centerX - _cropWidth / 2).clamp(_imageLeft, _imageLeft + _displayWidth - _cropWidth);
        _cropTop = (centerY - _cropHeight / 2).clamp(_imageTop, _imageTop + _displayHeight - _cropHeight);
      }
    });
  }

  void _moveCropBox(Offset delta) {
    setState(() {
      _cropLeft = (_cropLeft + delta.dx).clamp(_imageLeft, _imageLeft + _displayWidth - _cropWidth);
      _cropTop = (_cropTop + delta.dy).clamp(_imageTop, _imageTop + _displayHeight - _cropHeight);
    });
  }

  void _dragTopLeft(Offset delta) {
    setState(() {
      if (_aspectRatio != null) {
        final newLeft = (_cropLeft + delta.dx).clamp(_imageLeft, _cropLeft + _cropWidth - 30);
        final newWidth = _cropWidth + (_cropLeft - newLeft);
        final newHeight = newWidth / _aspectRatio!;
        final newTop = _cropTop + _cropHeight - newHeight;

        if (newTop >= _imageTop && newTop + newHeight <= _imageTop + _displayHeight) {
          _cropLeft = newLeft;
          _cropWidth = newWidth;
          _cropTop = newTop;
          _cropHeight = newHeight;
        }
      } else {
        final newLeft = (_cropLeft + delta.dx).clamp(_imageLeft, _cropLeft + _cropWidth - 30);
        final newTop = (_cropTop + delta.dy).clamp(_imageTop, _cropTop + _cropHeight - 30);
        _cropWidth += (_cropLeft - newLeft);
        _cropHeight += (_cropTop - newTop);
        _cropLeft = newLeft;
        _cropTop = newTop;
      }
    });
  }

  void _dragTopRight(Offset delta) {
    setState(() {
      if (_aspectRatio != null) {
        final newWidth = (_cropWidth + delta.dx).clamp(30.0, _imageLeft + _displayWidth - _cropLeft);
        final newHeight = newWidth / _aspectRatio!;
        final newTop = _cropTop + _cropHeight - newHeight;

        if (newTop >= _imageTop) {
          _cropWidth = newWidth;
          _cropHeight = newHeight;
          _cropTop = newTop;
        }
      } else {
        _cropWidth = (_cropWidth + delta.dx).clamp(30.0, _imageLeft + _displayWidth - _cropLeft);
        final newTop = (_cropTop + delta.dy).clamp(_imageTop, _cropTop + _cropHeight - 30);
        _cropHeight += (_cropTop - newTop);
        _cropTop = newTop;
      }
    });
  }

  void _dragBottomLeft(Offset delta) {
    setState(() {
      if (_aspectRatio != null) {
        final newLeft = (_cropLeft + delta.dx).clamp(_imageLeft, _cropLeft + _cropWidth - 30);
        final newWidth = _cropWidth + (_cropLeft - newLeft);
        final newHeight = newWidth / _aspectRatio!;

        if (_cropTop + newHeight <= _imageTop + _displayHeight) {
          _cropLeft = newLeft;
          _cropWidth = newWidth;
          _cropHeight = newHeight;
        }
      } else {
        final newLeft = (_cropLeft + delta.dx).clamp(_imageLeft, _cropLeft + _cropWidth - 30);
        _cropWidth += (_cropLeft - newLeft);
        _cropHeight = (_cropHeight + delta.dy).clamp(30.0, _imageTop + _displayHeight - _cropTop);
        _cropLeft = newLeft;
      }
    });
  }

  void _dragBottomRight(Offset delta) {
    setState(() {
      if (_aspectRatio != null) {
        final newWidth = (_cropWidth + delta.dx).clamp(30.0, _imageLeft + _displayWidth - _cropLeft);
        final newHeight = newWidth / _aspectRatio!;

        if (_cropTop + newHeight <= _imageTop + _displayHeight) {
          _cropWidth = newWidth;
          _cropHeight = newHeight;
        }
      } else {
        _cropWidth = (_cropWidth + delta.dx).clamp(30.0, _imageLeft + _displayWidth - _cropLeft);
        _cropHeight = (_cropHeight + delta.dy).clamp(30.0, _imageTop + _displayHeight - _cropTop);
      }
    });
  }

  void _onSubmit({required bool isPreview}) {
    final origW = widget.state.originalWidth?.toDouble() ?? 1;
    final origH = widget.state.originalHeight?.toDouble() ?? 1;
    final scaleX = origW / _displayWidth;
    final scaleY = origH / _displayHeight;

    final x = ((_cropLeft - _imageLeft) * scaleX).round().clamp(0, widget.state.originalWidth! - 1);
    final y = ((_cropTop - _imageTop) * scaleY).round().clamp(0, widget.state.originalHeight! - 1);
    final w = (_cropWidth * scaleX).round().clamp(1, widget.state.originalWidth! - x);
    final h = (_cropHeight * scaleY).round().clamp(1, widget.state.originalHeight! - y);

    if (isPreview) {
      context.read<ImageCropBloc>().add(ImageCropPreviewExecute(x: x, y: y, width: w, height: h));
    } else {
      context.read<ImageCropBloc>().add(ImageCropExecute(x: x, y: y, width: w, height: h));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        // File description header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.state.inputFile!.path.split('/').last,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${widget.state.originalWidth}×${widget.state.originalHeight} px',
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),

        // Workspace
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _initializeCropRegion(constraints.maxWidth, constraints.maxHeight);

                    final cropRect = Rect.fromLTWH(_cropLeft, _cropTop, _cropWidth, _cropHeight);
                    final imgRect = Rect.fromLTWH(_imageLeft, _imageTop, _displayWidth, _displayHeight);

                    return Stack(
                      children: [
                        // Base Image
                        Positioned(
                          left: _imageLeft,
                          top: _imageTop,
                          width: _displayWidth,
                          height: _displayHeight,
                          child: Image.file(
                            widget.state.inputFile!,
                            fit: BoxFit.fill,
                          ),
                        ),

                        // Mask Overlay & Bounding Box
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _CropOverlayPainter(
                              imageRect: imgRect,
                              cropRect: cropRect,
                            ),
                          ),
                        ),

                        // Draggable inside area (move whole crop box)
                        Positioned(
                          left: _cropLeft,
                          top: _cropTop,
                          width: _cropWidth,
                          height: _cropHeight,
                          child: GestureDetector(
                            onPanUpdate: (details) => _moveCropBox(details.delta),
                            child: Container(
                              color: Colors.transparent,
                            ),
                          ),
                        ),

                        // Corner Handles
                        Positioned(
                          left: _cropLeft - 15,
                          top: _cropTop - 15,
                          child: _CropHandle(onDrag: _dragTopLeft),
                        ),
                        Positioned(
                          left: _cropLeft + _cropWidth - 15,
                          top: _cropTop - 15,
                          child: _CropHandle(onDrag: _dragTopRight),
                        ),
                        Positioned(
                          left: _cropLeft - 15,
                          top: _cropTop + _cropHeight - 15,
                          child: _CropHandle(onDrag: _dragBottomLeft),
                        ),
                        Positioned(
                          left: _cropLeft + _cropWidth - 15,
                          top: _cropTop + _cropHeight - 15,
                          child: _CropHandle(onDrag: _dragBottomRight),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),

        // Aspect Ratio Selector
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                'Aspect Ratio: $_aspectLabel',
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _RatioChip(
                      label: 'Free',
                      selected: _aspectRatio == null,
                      onTap: () => _setAspectRatio(null, 'Free'),
                    ),
                    const SizedBox(width: 8),
                    _RatioChip(
                      label: '1:1',
                      selected: _aspectRatio == 1.0,
                      onTap: () => _setAspectRatio(1.0, '1:1 (Square)'),
                    ),
                    const SizedBox(width: 8),
                    _RatioChip(
                      label: '4:3',
                      selected: _aspectRatio == 4 / 3,
                      onTap: () => _setAspectRatio(4 / 3, '4:3'),
                    ),
                    const SizedBox(width: 8),
                    _RatioChip(
                      label: '16:9',
                      selected: _aspectRatio == 16 / 9,
                      onTap: () => _setAspectRatio(16 / 9, '16:9'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Actions
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _onSubmit(isPreview: true),
                  icon: const Icon(Icons.visibility_rounded),
                  label: const Text('Preview'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _onSubmit(isPreview: false),
                  icon: const Icon(Icons.crop_rounded),
                  label: const Text('Crop & Save'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RatioChip extends StatelessWidget {
  const _RatioChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _CropHandle extends StatelessWidget {
  const _CropHandle({required this.onDrag});
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) => onDrag(details.delta),
      child: Container(
        width: 32,
        height: 32,
        color: Colors.transparent, // Expand touch target
        child: Center(
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  _CropOverlayPainter({required this.imageRect, required this.cropRect});

  final Rect imageRect;
  final Rect cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // Dim regions outside cropRect
    final path = Path()
      ..addRect(imageRect)
      ..addRect(cropRect);
    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);

    // Bounding Box
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(cropRect, borderPaint);

    // Subtle 3x3 Grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final h1 = cropRect.top + cropRect.height / 3;
    final h2 = cropRect.top + 2 * cropRect.height / 3;
    canvas.drawLine(Offset(cropRect.left, h1), Offset(cropRect.right, h1), gridPaint);
    canvas.drawLine(Offset(cropRect.left, h2), Offset(cropRect.right, h2), gridPaint);

    final v1 = cropRect.left + cropRect.width / 3;
    final v2 = cropRect.left + 2 * cropRect.width / 3;
    canvas.drawLine(Offset(v1, cropRect.top), Offset(v1, cropRect.bottom), gridPaint);
    canvas.drawLine(Offset(v2, cropRect.top), Offset(v2, cropRect.bottom), gridPaint);
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return oldDelegate.imageRect != imageRect || oldDelegate.cropRect != cropRect;
  }
}
