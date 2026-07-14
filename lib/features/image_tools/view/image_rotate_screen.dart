import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_rotate_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageRotateScreen extends StatelessWidget {
  const ImageRotateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageRotateBloc(),
      child: const _ImageRotateView(),
    );
  }
}

class _ImageRotateView extends StatelessWidget {
  const _ImageRotateView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageRotateBloc, ImageRotateState>(
      listener: (context, state) {
        if (state.status == ImageRotateStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Rotated image from PrivacyToolKit',
            onDone: () => context.read<ImageRotateBloc>().add(const ImageRotateReset()),
          );
        } else if (state.status == ImageRotateStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Rotation failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Rotate Image')),
        body: BlocBuilder<ImageRotateBloc, ImageRotateState>(
          builder: (context, state) {
            if (state.status == ImageRotateStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Rotating image…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InputCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _AngleSelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context
                              .read<ImageRotateBloc>()
                              .add(const ImageRotateExecute())
                          : null,
                      icon: const Icon(Icons.rotate_right_rounded),
                      label: const Text('Rotate & Save'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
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

class _InputCard extends StatelessWidget {
  const _InputCard({required this.state});
  final ImageRotateState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<ImageRotateBloc>().add(const ImageRotateFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        state.inputFile!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.inputFile!.path.split('/').last,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<ImageRotateBloc>().add(const ImageRotateFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.add_photo_alternate_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick an image',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text(
                      'JPEG • PNG • WebP • BMP',
                      style: TextStyle(
                          fontSize: 11, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AngleSelector extends StatelessWidget {
  const _AngleSelector({required this.state});
  final ImageRotateState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rotation Angle',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [90, 180, 270].map((angle) {
            final selected = state.angle == angle;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('$angle°'),
                  selected: selected,
                  onSelected: (_) =>
                      context.read<ImageRotateBloc>().add(ImageRotateAngleChanged(angle)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
