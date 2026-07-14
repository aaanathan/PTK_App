import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_resize_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoResizeScreen extends StatelessWidget {
  const VideoResizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoResizeBloc(),
      child: const _VideoResizeView(),
    );
  }
}

class _VideoResizeView extends StatelessWidget {
  const _VideoResizeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoResizeBloc, VideoResizeState>(
      listener: (context, state) {
        if (state.status == VideoResizeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Resized Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoResizeBloc>().add(const VideoResizeReset()),
          );
        } else if (state.status == VideoResizeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Resize failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Resize Video')),
        body: BlocBuilder<VideoResizeBloc, VideoResizeState>(
          builder: (context, state) {
            if (state.status == VideoResizeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Resizing video…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _VideoPickerCard(
                    inputFile: state.inputFile,
                    onTap: () => context
                        .read<VideoResizeBloc>()
                        .add(const VideoResizeFilePicked()),
                  ),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Target resolution',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kResizePresets.map((preset) {
                        final label = kPresetLabels[preset] ?? preset;
                        return ChoiceChip(
                          label: Text('$label\n$preset',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11)),
                          selected: state.preset == preset,
                          onSelected: (_) => context
                              .read<VideoResizeBloc>()
                              .add(VideoResizePresetChanged(preset)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<VideoResizeBloc>()
                            .add(const VideoResizeExecute()),
                        icon: const Icon(Icons.photo_size_select_large_rounded),
                        label: const Text('Resize'),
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

class _VideoPickerCard extends StatelessWidget {
  const _VideoPickerCard({required this.inputFile, required this.onTap});
  final dynamic inputFile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = inputFile != null;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE11D48).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.video_file_rounded,
                        color: Color(0xFFE11D48),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        inputFile.path.split('/').last as String,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(onPressed: onTap, child: const Text('Change')),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.video_library_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick a video',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text(
                      'MP4 · MKV · AVI · MOV · WebM',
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
