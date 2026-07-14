import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_eraser_bloc.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageEraserScreen extends StatelessWidget {
  const ImageEraserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageEraserBloc(),
      child: const _ImageEraserView(),
    );
  }
}

class _ImageEraserView extends StatelessWidget {
  const _ImageEraserView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageEraserBloc, ImageEraserState>(
      listener: (context, state) {
        if (state.status == ImageEraserStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Transparent Image from PrivacyToolKit',
            onDone: () => context.read<ImageEraserBloc>().add(const ImageEraserReset()),
          );
        } else if (state.status == ImageEraserStatus.previewSuccess && state.previewFile != null) {
          PreviewSheet.show(
            context,
            originalFile: state.inputFile!,
            previewFile: state.previewFile!,
            type: PreviewType.image,
          );
        } else if (state.status == ImageEraserStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Erasure failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Remove Background')),
        body: BlocBuilder<ImageEraserBloc, ImageEraserState>(
          builder: (context, state) {
            if (state.status == ImageEraserStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Erasing background…'),
                  ],
                ),
              );
            }

            if (!state.hasInput) {
              return const _PickImageBody();
            }

            return _EraserWorkspace(state: state);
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
                onTap: () => context.read<ImageEraserBloc>().add(const ImageEraserFilePicked()),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.blur_on_rounded,
                        size: 64,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Image to Erase Background',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Optimized for clean solid or contrasting backgrounds',
                        style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () =>
                            context.read<ImageEraserBloc>().add(const ImageEraserFilePicked()),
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

class _EraserWorkspace extends StatelessWidget {
  const _EraserWorkspace({required this.state});
  final ImageEraserState state;

  void _showCustomColorDialog(BuildContext context, ImageEraserBloc bloc, List<int> currentColor) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        int r = currentColor[0];
        int g = currentColor[1];
        int b = currentColor[2];

        final presets = [
          const Color(0xFFEF4444), // Red
          const Color(0xFFF97316), // Orange
          const Color(0xFFEAB308), // Yellow
          const Color(0xFF22C55E), // Green
          const Color(0xFF06B6D4), // Cyan
          const Color(0xFF3B82F6), // Blue
          const Color(0xFF6366F1), // Indigo
          const Color(0xFF8B5CF6), // Purple
          const Color(0xFFEC4899), // Pink
          const Color(0xFFFFFFFF), // White
          const Color(0xFF6B7280), // Gray
          const Color(0xFF000000), // Black
        ];

        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            final colorScheme = theme.colorScheme;
            final selectedColor = Color.fromARGB(255, r, g, b);

            return AlertDialog(
              title: const Text('Custom Color Picker'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Color preview circle
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: selectedColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: colorScheme.outline, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Preset palette
                    Text(
                      'Popular Presets',
                      style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: presets.map((color) {
                        final isSelected = (color.r * 255).round() == r &&
                            (color.g * 255).round() == g &&
                            (color.b * 255).round() == b;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              r = (color.r * 255).round();
                              g = (color.g * 255).round();
                              b = (color.b * 255).round();
                            });
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
                                width: isSelected ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Sliders
                    _buildColorSlider(
                      label: 'Red',
                      value: r,
                      color: Colors.red,
                      onChanged: (val) => setState(() => r = val.round()),
                    ),
                    _buildColorSlider(
                      label: 'Green',
                      value: g,
                      color: Colors.green,
                      onChanged: (val) => setState(() => g = val.round()),
                    ),
                    _buildColorSlider(
                      label: 'Blue',
                      value: b,
                      color: Colors.blue,
                      onChanged: (val) => setState(() => b = val.round()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    bloc.add(ImageEraserColorPresetChanged('custom', customColor: [r, g, b]));
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildColorSlider({
    required String label,
    required int value,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const Spacer(),
              Text(value.toString(), style: const TextStyle(fontSize: 12)),
            ],
          ),
          Slider(
            value: value.toDouble(),
            max: 255,
            activeColor: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final target = state.targetColor;
    final displayColor = Color.fromARGB(255, target[0], target[1], target[2]);

    return Column(
      children: [
        // File details header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  state.inputFile!.path.split('/').last,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${state.originalWidth}×${state.originalHeight} px',
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),

        // Middle Image display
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
                child: _InteractiveImageDisplay(state: state),
              ),
            ),
          ),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Target Color Preset Title
                  Row(
                    children: [
                      Text(
                        'Target Color to Erase',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      // Color dot indicator
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: displayColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: colorScheme.outline, width: 1.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Color Presets Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Auto-Detect'),
                          selected: state.preset == 'auto',
                          onSelected: (_) => context
                              .read<ImageEraserBloc>()
                              .add(const ImageEraserColorPresetChanged('auto')),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('White'),
                          selected: state.preset == 'white',
                          onSelected: (_) => context
                              .read<ImageEraserBloc>()
                              .add(const ImageEraserColorPresetChanged('white')),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Black'),
                          selected: state.preset == 'black',
                          onSelected: (_) => context
                              .read<ImageEraserBloc>()
                              .add(const ImageEraserColorPresetChanged('black')),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Chroma Green'),
                          selected: state.preset == 'green',
                          onSelected: (_) => context
                              .read<ImageEraserBloc>()
                              .add(const ImageEraserColorPresetChanged('green')),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.colorize_rounded, size: 16),
                              const SizedBox(width: 6),
                              Text(state.preset == 'custom' ? 'Custom Color' : 'Color Picker'),
                            ],
                          ),
                          selected: state.preset == 'custom',
                          onSelected: (_) {
                            context.read<ImageEraserBloc>().add(
                              const ImageEraserColorPresetChanged('custom'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  if (state.preset == 'custom') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: state.isEyeDropperActive
                                  ? colorScheme.primaryContainer
                                  : null,
                              foregroundColor: state.isEyeDropperActive
                                  ? colorScheme.onPrimaryContainer
                                  : null,
                              side: state.isEyeDropperActive
                                  ? BorderSide.none
                                  : null,
                            ),
                            onPressed: () {
                              context.read<ImageEraserBloc>().add(
                                ImageEraserEyeDropperToggled(!state.isEyeDropperActive),
                              );
                            },
                            icon: const Icon(Icons.colorize_rounded),
                            label: Text(state.isEyeDropperActive ? 'Dropper Active' : 'Eye Dropper'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showCustomColorDialog(
                              context,
                              context.read<ImageEraserBloc>(),
                              state.targetColor,
                            ),
                            icon: const Icon(Icons.palette_rounded),
                            label: const Text('Palette Picker'),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const Divider(height: 24),

                  // Tolerance Slider
                  Row(
                    children: [
                      Text(
                        'Tolerance / Threshold',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${state.tolerance.round()}%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                  Slider(
                    value: state.tolerance,
                    min: 1,
                    max: 80,
                    divisions: 79,
                    onChanged: (val) => context
                        .read<ImageEraserBloc>()
                        .add(ImageEraserToleranceChanged(val)),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context
                      .read<ImageEraserBloc>()
                      .add(const ImageEraserPreviewExecute()),
                  icon: const Icon(Icons.visibility_rounded),
                  label: const Text('Preview'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context
                      .read<ImageEraserBloc>()
                      .add(const ImageEraserExecute()),
                  icon: const Icon(Icons.blur_on_rounded),
                  label: const Text('Remove Background'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InteractiveImageDisplay extends StatefulWidget {
  const _InteractiveImageDisplay({required this.state});
  final ImageEraserState state;

  @override
  State<_InteractiveImageDisplay> createState() => _InteractiveImageDisplayState();
}

class _InteractiveImageDisplayState extends State<_InteractiveImageDisplay> {
  Offset? _dragPosition;

  void _sample(Offset localPos, BoxConstraints constraints) {
    setState(() {
      _dragPosition = localPos;
    });
    context.read<ImageEraserBloc>().add(
      ImageEraserSampleColorAt(
        localX: localPos.dx,
        localY: localPos.dy,
        boxWidth: constraints.maxWidth,
        boxHeight: constraints.maxHeight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDropper = widget.state.isEyeDropperActive;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: isDropper
              ? (details) => _sample(details.localPosition, constraints)
              : null,
          onPanUpdate: isDropper
              ? (details) => _sample(details.localPosition, constraints)
              : null,
          onPanEnd: isDropper
              ? (_) => setState(() => _dragPosition = null)
              : null,
          onTapDown: isDropper
              ? (details) => _sample(details.localPosition, constraints)
              : null,
          child: Stack(
            children: [
              // The main image
              Center(
                child: Image.file(
                  widget.state.inputFile!,
                  fit: BoxFit.contain,
                ),
              ),

              // Helper message overlay when dropper is active but not dragging
              if (isDropper && _dragPosition == null)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.colorize_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Drag or tap on image to pick color',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Magnifying Glass / Color Preview Bubble following finger
              if (isDropper && _dragPosition != null)
                Positioned(
                  left: _dragPosition!.dx - 45,
                  top: _dragPosition!.dy - 95, // Positioned slightly above the finger
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.fromARGB(
                            255,
                            widget.state.targetColor[0],
                            widget.state.targetColor[1],
                            widget.state.targetColor[2],
                          ),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.colorize_rounded,
                            color: Colors.white,
                            size: 24,
                            shadows: [
                              Shadow(color: Colors.black45, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                      // Small downward arrow pointer
                      CustomPaint(
                        size: const Size(12, 6),
                        painter: _TrianglePainter(color: Colors.white),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
