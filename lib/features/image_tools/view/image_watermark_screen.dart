import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_watermark_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageWatermarkScreen extends StatelessWidget {
  const ImageWatermarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageWatermarkBloc(),
      child: const _ImageWatermarkView(),
    );
  }
}

class _ImageWatermarkView extends StatelessWidget {
  const _ImageWatermarkView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageWatermarkBloc, ImageWatermarkState>(
      listener: (context, state) {
        if (state.status == ImageWatermarkStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Watermarked Image from PrivacyToolKit',
            onDone: () => context.read<ImageWatermarkBloc>().add(const ImageWatermarkReset()),
          );
        } else if (state.status == ImageWatermarkStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Watermark failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Watermark')),
        body: BlocBuilder<ImageWatermarkBloc, ImageWatermarkState>(
          builder: (context, state) {
            if (state.status == ImageWatermarkStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Adding watermark…'),
                ]),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FileCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _TextInput(state: state),
                    const SizedBox(height: 20),
                    _PositionSelector(state: state),
                    const SizedBox(height: 20),
                    _OpacitySelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.isReady
                          ? () => context.read<ImageWatermarkBloc>().add(const ImageWatermarkExecute())
                          : null,
                      icon: const Icon(Icons.branding_watermark_rounded),
                      label: const Text('Add Watermark'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.state});
  final ImageWatermarkState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<ImageWatermarkBloc>().add(const ImageWatermarkFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.hasInput
              ? Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.image_rounded, color: Color(0xFF7C3AED)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.inputFile!.path.split('/').last,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<ImageWatermarkBloc>().add(const ImageWatermarkFilePicked()),
                    child: const Text('Change'),
                  ),
                ])
              : Column(children: [
                  Icon(Icons.image_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text('Tap to pick an image', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('JPG · PNG · BMP · GIF · WebP',
                      style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
                ]),
        ),
      ),
    );
  }
}

class _TextInput extends StatefulWidget {
  const _TextInput({required this.state});
  final ImageWatermarkState state;

  @override
  State<_TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<_TextInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.watermarkText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Watermark Text', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: 'e.g. CONFIDENTIAL',
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.characters,
          onChanged: (v) => context.read<ImageWatermarkBloc>().add(ImageWatermarkTextChanged(v)),
        ),
      ],
    );
  }
}

class _PositionSelector extends StatelessWidget {
  const _PositionSelector({required this.state});
  final ImageWatermarkState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Position', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: WatermarkPosition.values.map((pos) {
            return ChoiceChip(
              label: Text(pos.label, style: const TextStyle(fontSize: 12)),
              selected: state.position == pos,
              onSelected: (_) =>
                  context.read<ImageWatermarkBloc>().add(ImageWatermarkPositionChanged(pos)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _OpacitySelector extends StatelessWidget {
  const _OpacitySelector({required this.state});
  final ImageWatermarkState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Opacity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('${(state.opacity * 100).round()}%',
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: state.opacity, min: 0.1, max: 1.0, divisions: 18,
          label: '${(state.opacity * 100).round()}%',
          onChanged: (v) => context.read<ImageWatermarkBloc>().add(ImageWatermarkOpacityChanged(v)),
        ),
      ],
    );
  }
}
