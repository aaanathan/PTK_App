import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_volume_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioVolumeScreen extends StatelessWidget {
  const AudioVolumeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioVolumeBloc(),
      child: const _AudioVolumeView(),
    );
  }
}

class _AudioVolumeView extends StatelessWidget {
  const _AudioVolumeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioVolumeBloc, AudioVolumeState>(
      listener: (context, state) {
        if (state.status == AudioVolumeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Audio from PrivacyToolKit',
            onDone: () =>
                context.read<AudioVolumeBloc>().add(const AudioVolumeReset()),
          );
        } else if (state.status == AudioVolumeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Volume adjustment failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Change Volume')),
        body: BlocBuilder<AudioVolumeBloc, AudioVolumeState>(
          builder: (context, state) {
            if (state.status == AudioVolumeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Adjusting volume…'),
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
                    _VolumeSlider(state: state),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<AudioVolumeBloc>()
                            .add(const AudioVolumeExecute()),
                        icon: const Icon(Icons.volume_up_rounded),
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

class _AudioPickerCard extends StatelessWidget {
  const _AudioPickerCard({required this.state});
  final AudioVolumeState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () =>
            context.read<AudioVolumeBloc>().add(const AudioVolumeFilePicked()),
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
                          .read<AudioVolumeBloc>()
                          .add(const AudioVolumeFilePicked()),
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
                      'MP3 · WAV · AAC · M4A · OGG · FLAC',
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

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({required this.state});
  final AudioVolumeState state;

  String get _label {
    final v = state.volumeMultiplier;
    if (v < 0.5) return 'Very quiet';
    if (v < 1.0) return 'Quieter';
    if (v == 1.0) return 'Original';
    if (v <= 1.5) return 'Louder';
    return 'Very loud';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Volume: ${state.volumeMultiplier.toStringAsFixed(1)}x',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              _label,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.volumeMultiplier,
          min: 0.1,
          max: 3.0,
          divisions: 29,
          label: '${state.volumeMultiplier.toStringAsFixed(1)}x',
          onChanged: (v) =>
              context.read<AudioVolumeBloc>().add(AudioVolumeChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0.1x (quietest)',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '3.0x (loudest)',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
