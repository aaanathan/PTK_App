import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_volume_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoVolumeScreen extends StatelessWidget {
  const VideoVolumeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoVolumeBloc(),
      child: const _VideoVolumeView(),
    );
  }
}

class _VideoVolumeView extends StatelessWidget {
  const _VideoVolumeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoVolumeBloc, VideoVolumeState>(
      listener: (context, state) {
        if (state.status == VideoVolumeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Video with adjusted volume from PrivacyToolKit',
            onDone: () => context.read<VideoVolumeBloc>().add(const VideoVolumeReset()),
          );
        } else if (state.status == VideoVolumeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Volume adjustment failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Adjust Video Volume')),
        body: BlocBuilder<VideoVolumeBloc, VideoVolumeState>(
          builder: (context, state) {
            if (state.status == VideoVolumeStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Adjusting volume…'),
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
                    _VolumeControls(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<VideoVolumeBloc>().add(const VideoVolumeExecute()),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Apply Volume'),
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
  final VideoVolumeState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<VideoVolumeBloc>().add(const VideoVolumeFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.hasInput
              ? Row(children: [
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
                    onPressed: () => context.read<VideoVolumeBloc>().add(const VideoVolumeFilePicked()),
                    child: const Text('Change'),
                  ),
                ])
              : Column(children: [
                  Icon(Icons.video_file_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text('Tap to pick a video file', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                ]),
        ),
      ),
    );
  }
}

class _VolumeControls extends StatelessWidget {
  const _VolumeControls({required this.state});
  final VideoVolumeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VideoVolumeBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Volume', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(
              state.muted ? 'Muted' : '${state.volume.toStringAsFixed(1)}x',
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Slider(
          value: state.muted ? 0.0 : state.volume,
          min: 0.0, max: 3.0, divisions: 30,
          label: state.muted ? 'Muted' : '${state.volume.toStringAsFixed(1)}x',
          onChanged: (v) {
            if (v == 0) {
              bloc.add(const VideoVolumeMuteToggled());
            } else {
              bloc.add(VideoVolumeChanged(v));
            }
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0x (mute)', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text('3x (louder)', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Mute audio'),
          value: state.muted,
          onChanged: (_) => bloc.add(const VideoVolumeMuteToggled()),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
