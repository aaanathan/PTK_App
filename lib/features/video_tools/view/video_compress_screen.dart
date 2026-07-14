import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_compress_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoCompressScreen extends StatelessWidget {
  const VideoCompressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoCompressBloc(),
      child: const _VideoCompressView(),
    );
  }
}

class _VideoCompressView extends StatelessWidget {
  const _VideoCompressView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoCompressBloc, VideoCompressState>(
      listener: (context, state) {
        if (state.status == VideoCompressStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Compressed Video from PrivacyToolKit',
            onDone: () => context.read<VideoCompressBloc>().add(const VideoCompressReset()),
          );
        } else if (state.status == VideoCompressStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Compression failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Compress Video')),
        body: BlocBuilder<VideoCompressBloc, VideoCompressState>(
          builder: (context, state) {
            if (state.status == VideoCompressStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Compressing video…'),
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
                    Text('Quality', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    ...VideoCompressQuality.values.map((q) {
                      return RadioListTile<VideoCompressQuality>(
                        title: Text(q.label),
                        subtitle: Text('CRF ${q.crf}', style: const TextStyle(fontSize: 12)),
                        value: q,
                        groupValue: state.quality,
                        onChanged: (v) {
                          if (v != null) {
                            context.read<VideoCompressBloc>().add(VideoCompressQualityChanged(v));
                          }
                        },
                        contentPadding: EdgeInsets.zero,
                      );
                    }),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<VideoCompressBloc>().add(const VideoCompressExecute()),
                      icon: const Icon(Icons.compress_rounded),
                      label: const Text('Compress Video'),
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
  final VideoCompressState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<VideoCompressBloc>().add(const VideoCompressFilePicked()),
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
                    onPressed: () => context.read<VideoCompressBloc>().add(const VideoCompressFilePicked()),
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
