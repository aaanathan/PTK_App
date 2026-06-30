import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_convert_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioConvertScreen extends StatelessWidget {
  const AudioConvertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioConvertBloc(),
      child: const _AudioConvertView(),
    );
  }
}

class _AudioConvertView extends StatelessWidget {
  const _AudioConvertView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioConvertBloc, AudioConvertState>(
      listener: (context, state) {
        if (state.status == AudioConvertStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Audio from PrivacyToolKit',
            onDone: () =>
                context.read<AudioConvertBloc>().add(const AudioConvertReset()),
          );
        } else if (state.status == AudioConvertStatus.failure) {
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
        body: BlocBuilder<AudioConvertBloc, AudioConvertState>(
          builder: (context, state) {
            if (state.status == AudioConvertStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Converting audio…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AudioPickerCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Output format',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _FormatPicker(selected: state.targetFormat),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<AudioConvertBloc>()
                            .add(const AudioConvertExecute()),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: Text(
                            'Convert to ${state.targetFormat.toUpperCase()}'),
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

class _AudioPickerCard extends StatelessWidget {
  const _AudioPickerCard({required this.state});
  final AudioConvertState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () =>
            context.read<AudioConvertBloc>().add(const AudioConvertFilePicked()),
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
                        color: const Color(0xFF059669).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.audio_file_rounded,
                        color: Color(0xFF059669),
                        size: 24,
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
                      onPressed: () => context
                          .read<AudioConvertBloc>()
                          .add(const AudioConvertFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.audio_file_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to pick an audio file',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MP3 · WAV · AAC · FLAC · OGG · M4A',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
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
  final String selected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AudioConvertState.supportedFormats
          .map(
            (f) => ChoiceChip(
              label: Text(f.toUpperCase()),
              selected: selected == f,
              onSelected: (_) => context
                  .read<AudioConvertBloc>()
                  .add(AudioConvertFormatChanged(f)),
            ),
          )
          .toList(),
    );
  }
}
