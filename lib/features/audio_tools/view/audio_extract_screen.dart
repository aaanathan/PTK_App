import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_extract_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioExtractScreen extends StatelessWidget {
  const AudioExtractScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioExtractBloc(),
      child: const _AudioExtractView(),
    );
  }
}

class _AudioExtractView extends StatelessWidget {
  const _AudioExtractView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioExtractBloc, AudioExtractState>(
      listener: (context, state) {
        if (state.status == AudioExtractStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Extracted Audio from PrivacyToolKit',
            onDone: () => context.read<AudioExtractBloc>().add(const AudioExtractReset()),
          );
        } else if (state.status == AudioExtractStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Extraction failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Extract Audio from Video')),
        body: BlocBuilder<AudioExtractBloc, AudioExtractState>(
          builder: (context, state) {
            if (state.status == AudioExtractStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Extracting audio…'),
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
                    Text('Output Format', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: AudioExtractState.supportedFormats.map((fmt) {
                        return ChoiceChip(
                          label: Text(fmt.toUpperCase()),
                          selected: state.targetFormat == fmt,
                          onSelected: (_) =>
                              context.read<AudioExtractBloc>().add(AudioExtractFormatChanged(fmt)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<AudioExtractBloc>().add(const AudioExtractExecute()),
                      icon: const Icon(Icons.audio_file_rounded),
                      label: const Text('Extract Audio'),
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
  final AudioExtractState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<AudioExtractBloc>().add(const AudioExtractFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.hasInput
              ? Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE11D48).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.video_file_rounded, color: Color(0xFFE11D48)),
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
                      onPressed: () => context.read<AudioExtractBloc>().add(const AudioExtractFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.video_file_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick a video file', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text('MP4 · MKV · AVI · MOV · WebM',
                        style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}
