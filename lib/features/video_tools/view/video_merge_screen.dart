import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_merge_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoMergeScreen extends StatelessWidget {
  const VideoMergeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoMergeBloc(),
      child: const _VideoMergeView(),
    );
  }
}

class _VideoMergeView extends StatelessWidget {
  const _VideoMergeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoMergeBloc, VideoMergeState>(
      listener: (context, state) {
        if (state.status == VideoMergeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Merged Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoMergeBloc>().add(const VideoMergeReset()),
          );
        } else if (state.status == VideoMergeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Merge failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Merge Videos')),
        body: BlocBuilder<VideoMergeBloc, VideoMergeState>(
          builder: (context, state) {
            if (state.status == VideoMergeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Merging videos…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context
                        .read<VideoMergeBloc>()
                        .add(const VideoMergeFilesAdded()),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Videos'),
                  ),
                  if (state.hasFiles) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Videos to merge (${state.inputFiles.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ...state.inputFiles.asMap().entries.map((entry) {
                      final index = entry.key;
                      final file = entry.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.video_file_rounded,
                              color: Color(0xFF7C3AED),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            file.path.split('/').last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle: Text(
                            '${index + 1} of ${state.inputFiles.length}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline_rounded),
                            color: Theme.of(context).colorScheme.error,
                            onPressed: () => context
                                .read<VideoMergeBloc>()
                                .add(VideoMergeFileRemoved(index)),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    if (!state.canMerge)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Add at least 2 videos to merge',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.canMerge
                            ? () => context
                                .read<VideoMergeBloc>()
                                .add(const VideoMergeExecute())
                            : null,
                        icon: const Icon(Icons.call_merge_rounded),
                        label: const Text('Merge Videos'),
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
