import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_rotate_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoRotateScreen extends StatelessWidget {
  const VideoRotateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoRotateBloc(),
      child: const _VideoRotateView(),
    );
  }
}

class _VideoRotateView extends StatelessWidget {
  const _VideoRotateView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoRotateBloc, VideoRotateState>(
      listener: (context, state) {
        if (state.status == VideoRotateStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Rotated Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoRotateBloc>().add(const VideoRotateReset()),
          );
        } else if (state.status == VideoRotateStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Transform failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Rotate & Flip Video')),
        body: BlocBuilder<VideoRotateBloc, VideoRotateState>(
          builder: (context, state) {
            if (state.status == VideoRotateStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Applying transform…'),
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
                        .read<VideoRotateBloc>()
                        .add(const VideoRotateFilePicked()),
                  ),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Transform',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: VideoTransform.values.map((t) {
                        return ChoiceChip(
                          label: Text(t.label),
                          selected: state.transform == t,
                          onSelected: (_) => context
                              .read<VideoRotateBloc>()
                              .add(VideoRotateTransformChanged(t)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<VideoRotateBloc>()
                            .add(const VideoRotateExecute()),
                        icon: const Icon(Icons.rotate_right_rounded),
                        label: const Text('Apply'),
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
