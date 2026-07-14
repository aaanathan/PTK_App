import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_filter_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageFilterScreen extends StatelessWidget {
  const ImageFilterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageFilterBloc(),
      child: const _ImageFilterView(),
    );
  }
}

class _ImageFilterView extends StatelessWidget {
  const _ImageFilterView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageFilterBloc, ImageFilterState>(
      listener: (context, state) {
        if (state.status == ImageFilterStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Filtered image from PrivacyToolKit',
            onDone: () => context.read<ImageFilterBloc>().add(const ImageFilterReset()),
          );
        } else if (state.status == ImageFilterStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Filter failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Image Filters')),
        body: BlocBuilder<ImageFilterBloc, ImageFilterState>(
          builder: (context, state) {
            if (state.status == ImageFilterStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Applying filter…'),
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
                    _FilterSelector(state: state),
                    if (state.filter == ImageFilterType.brightness) ...[
                      const SizedBox(height: 20),
                      _BrightnessSlider(state: state),
                    ],
                    if (state.filter == ImageFilterType.contrast) ...[
                      const SizedBox(height: 20),
                      _ContrastSlider(state: state),
                    ],
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context
                              .read<ImageFilterBloc>()
                              .add(const ImageFilterExecute())
                          : null,
                      icon: const Icon(Icons.auto_fix_high_rounded),
                      label: const Text('Apply Filter'),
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
  final ImageFilterState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<ImageFilterBloc>().add(const ImageFilterFilePicked()),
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
                          context.read<ImageFilterBloc>().add(const ImageFilterFilePicked()),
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

class _FilterSelector extends StatelessWidget {
  const _FilterSelector({required this.state});
  final ImageFilterState state;

  static const _filterLabels = {
    ImageFilterType.grayscale: 'Grayscale',
    ImageFilterType.sepia: 'Sepia',
    ImageFilterType.brightness: 'Brightness',
    ImageFilterType.contrast: 'Contrast',
    ImageFilterType.invert: 'Invert Colors',
    ImageFilterType.emboss: 'Emboss',
    ImageFilterType.sobel: 'Edge Detection',
    ImageFilterType.blur: 'Blur',
    ImageFilterType.pixelate: 'Pixelate',
    ImageFilterType.vignette: 'Vignette',
    ImageFilterType.monochrome: 'Monochrome',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filter',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ImageFilterType.grayscale,
            ImageFilterType.sepia,
            ImageFilterType.brightness,
            ImageFilterType.contrast,
            ImageFilterType.invert,
            ImageFilterType.emboss,
            ImageFilterType.sobel,
            ImageFilterType.blur,
            ImageFilterType.pixelate,
            ImageFilterType.vignette,
            ImageFilterType.monochrome,
          ].map((filter) {
            return ChoiceChip(
              label: Text(_filterLabels[filter]!),
              selected: state.filter == filter,
              onSelected: (_) =>
                  context.read<ImageFilterBloc>().add(ImageFilterTypeChanged(filter)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BrightnessSlider extends StatelessWidget {
  const _BrightnessSlider({required this.state});
  final ImageFilterState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Brightness',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              '${(state.brightness * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.brightness,
          min: -1.0,
          max: 1.0,
          divisions: 20,
          label: '${(state.brightness * 100).round()}%',
          onChanged: (v) =>
              context.read<ImageFilterBloc>().add(ImageFilterBrightnessChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Darker',
                style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text('Brighter',
                style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _ContrastSlider extends StatelessWidget {
  const _ContrastSlider({required this.state});
  final ImageFilterState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Contrast',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              '${(state.contrast * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.contrast,
          min: -1.0,
          max: 1.0,
          divisions: 20,
          label: '${(state.contrast * 100).round()}%',
          onChanged: (v) =>
              context.read<ImageFilterBloc>().add(ImageFilterContrastChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Lower',
                style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text('Higher',
                style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}
