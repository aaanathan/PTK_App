import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_convert_bloc.dart';
import 'package:ptk_app/features/image_tools/domain/image_file.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageConvertScreen extends StatelessWidget {
  const ImageConvertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageConvertBloc(),
      child: const _ImageConvertView(),
    );
  }
}

class _ImageConvertView extends StatelessWidget {
  const _ImageConvertView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageConvertBloc, ImageConvertState>(
      listener: (context, state) {
        if (state.status == ImageConvertStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Image from PrivacyToolKit',
            onDone: () => context.read<ImageConvertBloc>().add(const ImageConvertReset()),
          );
        } else if (state.status == ImageConvertStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Conversion failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Convert Format')),
        body: BlocBuilder<ImageConvertBloc, ImageConvertState>(
          builder: (context, state) {
            if (state.status == ImageConvertStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Converting image…'),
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
                  const SizedBox(height: 20),
                  if (state.hasInput) ...[
                    Text(
                      'Output format',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _FormatPicker(selected: state.outputFormat),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<ImageConvertBloc>()
                            .add(const ImageConvertExecute()),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: Text('Convert to ${state.outputFormat.label}'),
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
  final ImageConvertState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<ImageConvertBloc>().add(const ImageConvertFilePicked()),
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
                            '${state.inputWidth}×${state.inputHeight} · '
                            '${((state.inputSizeBytes ?? 0) / 1024).toStringAsFixed(0)} KB',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<ImageConvertBloc>()
                          .add(const ImageConvertFilePicked()),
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
                      'JPEG • PNG • WebP • BMP • GIF • TIFF • ICO',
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

class _FormatPicker extends StatelessWidget {
  const _FormatPicker({required this.selected});
  final ImageFormat selected;

  @override
  Widget build(BuildContext context) {
    const formats = ImageFormat.values;
    return Wrap(
      spacing: 8,
      children: formats
          .map((f) => ChoiceChip(
                label: Text(f.label),
                selected: selected == f,
                onSelected: (_) =>
                    context.read<ImageConvertBloc>().add(ImageConvertFormatChanged(f)),
              ))
          .toList(),
    );
  }
}
