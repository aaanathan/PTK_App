import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_text_overlay_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoTextOverlayScreen extends StatelessWidget {
  const VideoTextOverlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoTextOverlayBloc(),
      child: const _VideoTextOverlayView(),
    );
  }
}

class _VideoTextOverlayView extends StatelessWidget {
  const _VideoTextOverlayView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoTextOverlayBloc, VideoTextOverlayState>(
      listener: (context, state) {
        if (state.status == VideoTextOverlayStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Video with text overlay from PrivacyToolKit',
            onDone: () => context.read<VideoTextOverlayBloc>().add(const VideoTextOverlayReset()),
          );
        } else if (state.status == VideoTextOverlayStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Text overlay failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Text Overlay')),
        body: BlocBuilder<VideoTextOverlayBloc, VideoTextOverlayState>(
          builder: (context, state) {
            if (state.status == VideoTextOverlayStatus.processing) {
              return const Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Rendering text overlay…'),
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
                    _TextInput(state: state),
                    const SizedBox(height: 20),
                    _PositionSelector(state: state),
                    const SizedBox(height: 20),
                    _FontSizeSelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.isReady
                          ? () => context.read<VideoTextOverlayBloc>().add(const VideoTextOverlayExecute())
                          : null,
                      icon: const Icon(Icons.text_fields_rounded),
                      label: const Text('Add Text'),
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
  final VideoTextOverlayState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => context.read<VideoTextOverlayBloc>().add(const VideoTextOverlayFilePicked()),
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
                    onPressed: () => context.read<VideoTextOverlayBloc>().add(const VideoTextOverlayFilePicked()),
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

class _TextInput extends StatefulWidget {
  const _TextInput({required this.state});
  final VideoTextOverlayState state;

  @override
  State<_TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<_TextInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.overlayText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Text', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: 'Enter overlay text…',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => context.read<VideoTextOverlayBloc>().add(VideoTextOverlayTextChanged(v)),
        ),
      ],
    );
  }
}

class _PositionSelector extends StatelessWidget {
  const _PositionSelector({required this.state});
  final VideoTextOverlayState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Position', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: VideoTextPosition.values.map((pos) {
            return ChoiceChip(
              label: Text(pos.label, style: const TextStyle(fontSize: 12)),
              selected: state.position == pos,
              onSelected: (_) =>
                  context.read<VideoTextOverlayBloc>().add(VideoTextOverlayPositionChanged(pos)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _FontSizeSelector extends StatelessWidget {
  const _FontSizeSelector({required this.state});
  final VideoTextOverlayState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Font Size', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('${state.fontSize.toInt()}px',
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: state.fontSize, min: 16, max: 96, divisions: 20,
          label: '${state.fontSize.toInt()}px',
          onChanged: (v) => context.read<VideoTextOverlayBloc>().add(VideoTextOverlayFontSizeChanged(v)),
        ),
      ],
    );
  }
}
