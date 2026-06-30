import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_speed_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioSpeedScreen extends StatelessWidget {
  const AudioSpeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioSpeedBloc(),
      child: const _AudioSpeedView(),
    );
  }
}

class _AudioSpeedView extends StatelessWidget {
  const _AudioSpeedView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioSpeedBloc, AudioSpeedState>(
      listener: (context, state) {
        if (state.status == AudioSpeedStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Speed-adjusted Audio from PrivacyToolKit',
            onDone: () => context.read<AudioSpeedBloc>().add(const AudioSpeedReset()),
          );
        } else if (state.status == AudioSpeedStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Speed change failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Change Audio Speed')),
        body: BlocBuilder<AudioSpeedBloc, AudioSpeedState>(
          builder: (context, state) {
            if (state.status == AudioSpeedStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Adjusting speed…'),
                ]),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FileCard(state: state),
                  if (state.inputFile != null) ...[
                    const SizedBox(height: 20),
                    _SpeedSelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<AudioSpeedBloc>().add(const AudioSpeedExecute()),
                      icon: const Icon(Icons.speed_rounded),
                      label: const Text('Apply Speed'),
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
  final AudioSpeedState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<AudioSpeedBloc>().add(const AudioSpeedFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.inputFile != null
              ? Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.audio_file_rounded, color: Color(0xFF059669)),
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
                      onPressed: () => context.read<AudioSpeedBloc>().add(const AudioSpeedFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.audio_file_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick an audio file', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SpeedSelector extends StatelessWidget {
  const _SpeedSelector({required this.state});
  final AudioSpeedState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Speed', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('${state.speed.toStringAsFixed(2)}x',
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: state.speed,
          min: 0.5,
          max: 2.0,
          divisions: 15,
          label: '${state.speed.toStringAsFixed(2)}x',
          onChanged: (v) => context.read<AudioSpeedBloc>().add(AudioSpeedChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0.5x (slower)', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text('2.0x (faster)', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [0.5, 0.75, 1.25, 1.5, 2.0].map((speed) {
            return ChoiceChip(
              label: Text('${speed}x'),
              selected: (state.speed - speed).abs() < 0.01,
              onSelected: (_) => context.read<AudioSpeedBloc>().add(AudioSpeedChanged(speed)),
            );
          }).toList(),
        ),
      ],
    );
  }
}
