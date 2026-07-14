import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_trim_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoTrimScreen extends StatelessWidget {
  const VideoTrimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoTrimBloc(),
      child: const _VideoTrimView(),
    );
  }
}

class _VideoTrimView extends StatelessWidget {
  const _VideoTrimView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoTrimBloc, VideoTrimState>(
      listener: (context, state) {
        if (state.status == VideoTrimStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Trimmed Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoTrimBloc>().add(const VideoTrimReset()),
          );
        } else if (state.status == VideoTrimStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Trim failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Trim Video')),
        body: BlocBuilder<VideoTrimBloc, VideoTrimState>(
          builder: (context, state) {
            if (state.status == VideoTrimStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Trimming video…'),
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
                    onTap: () =>
                        context.read<VideoTrimBloc>().add(const VideoTrimFilePicked()),
                  ),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _TimeField(
                      label: 'Start time (seconds)',
                      value: state.startSeconds,
                      onChanged: (v) => context
                          .read<VideoTrimBloc>()
                          .add(VideoTrimStartChanged(v)),
                    ),
                    const SizedBox(height: 12),
                    _TimeField(
                      label: 'End time (seconds)',
                      value: state.endSeconds,
                      onChanged: (v) => context
                          .read<VideoTrimBloc>()
                          .add(VideoTrimEndChanged(v)),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<VideoTrimBloc>()
                            .add(const VideoTrimExecute()),
                        icon: const Icon(Icons.content_cut_rounded),
                        label: const Text('Trim Video'),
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

class _TimeField extends StatefulWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<_TimeField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toStringAsFixed(1));
  }

  @override
  void didUpdateWidget(_TimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final newText = widget.value.toStringAsFixed(1);
      if (_controller.text != newText) {
        _controller.text = newText;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        suffixText: 's',
      ),
      onChanged: (v) {
        final parsed = double.tryParse(v);
        if (parsed != null) widget.onChanged(parsed);
      },
    );
  }
}
