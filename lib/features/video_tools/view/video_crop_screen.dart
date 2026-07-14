import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_crop_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoCropScreen extends StatelessWidget {
  const VideoCropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoCropBloc(),
      child: const _VideoCropView(),
    );
  }
}

class _VideoCropView extends StatelessWidget {
  const _VideoCropView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoCropBloc, VideoCropState>(
      listener: (context, state) {
        if (state.status == VideoCropStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Cropped Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoCropBloc>().add(const VideoCropReset()),
          );
        } else if (state.status == VideoCropStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Crop failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Crop Video')),
        body: BlocBuilder<VideoCropBloc, VideoCropState>(
          builder: (context, state) {
            if (state.status == VideoCropStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Cropping video…'),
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
                    onTap: () => context
                        .read<VideoCropBloc>()
                        .add(const VideoCropFilePicked()),
                  ),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _CropFields(state: state),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<VideoCropBloc>()
                            .add(const VideoCropExecute()),
                        icon: const Icon(Icons.crop_rounded),
                        label: const Text('Crop'),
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

class _CropFields extends StatelessWidget {
  const _CropFields({required this.state});
  final VideoCropState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Crop dimensions',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _IntField(
                label: 'Width (px)',
                value: state.cropWidth,
                onChanged: (v) =>
                    context.read<VideoCropBloc>().add(VideoCropWidthChanged(v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _IntField(
                label: 'Height (px)',
                value: state.cropHeight,
                onChanged: (v) =>
                    context.read<VideoCropBloc>().add(VideoCropHeightChanged(v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Offset (top-left origin)',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _IntField(
                label: 'X offset (px)',
                value: state.cropX,
                onChanged: (v) =>
                    context.read<VideoCropBloc>().add(VideoCropXChanged(v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _IntField(
                label: 'Y offset (px)',
                value: state.cropY,
                onChanged: (v) =>
                    context.read<VideoCropBloc>().add(VideoCropYChanged(v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _IntField extends StatefulWidget {
  const _IntField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_IntField> createState() => _IntFieldState();
}

class _IntFieldState extends State<_IntField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(_IntField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final newText = widget.value.toString();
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
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (v) {
        final parsed = int.tryParse(v);
        if (parsed != null) widget.onChanged(parsed);
      },
    );
  }
}
