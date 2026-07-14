import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_compress_bloc.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageCompressScreen extends StatelessWidget {
  const ImageCompressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageCompressBloc(),
      child: const _ImageCompressView(),
    );
  }
}

class _ImageCompressView extends StatelessWidget {
  const _ImageCompressView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageCompressBloc, ImageCompressState>(
      listener: (context, state) {
        if (state.status == ImageCompressStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Image from PrivacyToolKit',
            onDone: () =>
                context.read<ImageCompressBloc>().add(const ImageCompressReset()),
          );
        } else if (state.status == ImageCompressStatus.previewSuccess && state.previewFile != null) {
          PreviewSheet.show(
            context,
            originalFile: state.inputFile!,
            previewFile: state.previewFile!,
            type: PreviewType.image,
          );
        } else if (state.status == ImageCompressStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Compression failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Compress Image')),
        body: BlocBuilder<ImageCompressBloc, ImageCompressState>(
          builder: (context, state) {
            if (state.status == ImageCompressStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Compressing image…'),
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
                    _QualitySlider(state: state),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => context
                                .read<ImageCompressBloc>()
                                .add(const ImageCompressPreviewExecute()),
                            icon: const Icon(Icons.visibility_rounded),
                            label: const Text('Preview'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => context
                                .read<ImageCompressBloc>()
                                .add(const ImageCompressExecute()),
                            icon: const Icon(Icons.compress_rounded),
                            label: const Text('Compress'),
                          ),
                        ),
                      ],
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
  final ImageCompressState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;
    final sizeMb = hasFile
        ? '${((state.inputSizeBytes ?? 0) / (1024 * 1024)).toStringAsFixed(2)} MB'
        : null;

    return Card(
      child: InkWell(
        onTap: () =>
            context.read<ImageCompressBloc>().add(const ImageCompressFilePicked()),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.inputFile!.path.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sizeMb ?? '',
                            style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<ImageCompressBloc>()
                          .add(const ImageCompressFilePicked()),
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
                      'JPEG • PNG • WebP',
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

class _QualitySlider extends StatelessWidget {
  const _QualitySlider({required this.state});
  final ImageCompressState state;

  String get _qualityLabel => switch (state.quality) {
        >= 85 => 'High quality',
        >= 60 => 'Balanced',
        >= 40 => 'Medium quality',
        _ => 'Maximum compression',
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'JPEG quality: ${state.quality}%',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              _qualityLabel,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.quality.toDouble(),
          min: 5,
          max: 100,
          divisions: 19,
          label: '${state.quality}%',
          onChanged: (v) => context
              .read<ImageCompressBloc>()
              .add(ImageCompressQualityChanged(v.round())),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Smallest file',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            Text(
              'Best quality',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
