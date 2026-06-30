import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_merge_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioMergeScreen extends StatelessWidget {
  const AudioMergeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioMergeBloc(),
      child: const _AudioMergeView(),
    );
  }
}

class _AudioMergeView extends StatelessWidget {
  const _AudioMergeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioMergeBloc, AudioMergeState>(
      listener: (context, state) {
        if (state.status == AudioMergeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Audio from PrivacyToolKit',
            onDone: () => context.read<AudioMergeBloc>().add(const AudioMergeReset()),
          );
        } else if (state.status == AudioMergeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Merge failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Merge Audio')),
        body: BlocBuilder<AudioMergeBloc, AudioMergeState>(
          builder: (context, state) {
            if (state.status == AudioMergeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Merging audio files…'),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _AddFilesButton(),
                        if (state.inputFiles.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Files to merge (${state.inputFiles.length})',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          _FileList(state: state),
                        ] else ...[
                          const SizedBox(height: 32),
                          _EmptyState(),
                        ],
                      ],
                    ),
                  ),
                ),
                if (state.inputFiles.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.canExecute
                            ? () => context
                                .read<AudioMergeBloc>()
                                .add(const AudioMergeExecute())
                            : null,
                        icon: const Icon(Icons.merge_rounded),
                        label: Text(
                          state.canExecute
                              ? 'Merge ${state.inputFiles.length} files'
                              : 'Add at least 2 files',
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AddFilesButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () =>
          context.read<AudioMergeBloc>().add(const AudioMergeFilesAdded()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add audio files'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.queue_music_rounded, size: 64, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            'No files added yet',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Add at least 2 audio files to merge',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FileList extends StatelessWidget {
  const _FileList({required this.state});
  final AudioMergeState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < state.inputFiles.length; i++)
          _FileListTile(
            index: i,
            fileName: state.inputFiles[i].path.split('/').last,
            onRemove: () => context
                .read<AudioMergeBloc>()
                .add(AudioMergeFileRemoved(i)),
          ),
      ],
    );
  }
}

class _FileListTile extends StatelessWidget {
  const _FileListTile({
    required this.index,
    required this.fileName,
    required this.onRemove,
  });

  final int index;
  final String fileName;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF059669).withValues(alpha: 0.12),
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Color(0xFF059669),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        trailing: IconButton(
          icon: Icon(Icons.close_rounded, color: colorScheme.error),
          onPressed: onRemove,
          tooltip: 'Remove',
        ),
      ),
    );
  }
}
