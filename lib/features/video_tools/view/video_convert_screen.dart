import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_convert_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoConvertScreen extends StatelessWidget {
  const VideoConvertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoConvertBloc(),
      child: const _VideoConvertView(),
    );
  }
}

class _VideoConvertView extends StatelessWidget {
  const _VideoConvertView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoConvertBloc, VideoConvertState>(
      listener: (context, state) {
        if (state.status == VideoConvertStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Converted Video from PrivacyToolKit',
            onDone: () => context.read<VideoConvertBloc>().add(const VideoConvertReset()),
          );
        } else if (state.status == VideoConvertStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Conversion failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Convert Video Format')),
        body: BlocBuilder<VideoConvertBloc, VideoConvertState>(
          builder: (context, state) {
            if (state.status == VideoConvertStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Converting video…'),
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
                      children: VideoConvertState.supportedFormats.map((fmt) {
                        return ChoiceChip(
                          label: Text(fmt.toUpperCase()),
                          selected: state.targetFormat == fmt,
                          onSelected: (_) =>
                              context.read<VideoConvertBloc>().add(VideoConvertFormatChanged(fmt)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<VideoConvertBloc>().add(const VideoConvertExecute()),
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: const Text('Convert Video'),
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
  final VideoConvertState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<VideoConvertBloc>().add(const VideoConvertFilePicked()),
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
                    onPressed: () => context.read<VideoConvertBloc>().add(const VideoConvertFilePicked()),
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
