import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_tools/bloc/image_resize_bloc.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageResizeScreen extends StatelessWidget {
  const ImageResizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageResizeBloc(),
      child: const _ImageResizeView(),
    );
  }
}

class _ImageResizeView extends StatelessWidget {
  const _ImageResizeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageResizeBloc, ImageResizeState>(
      listener: (context, state) {
        if (state.status == ImageResizeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Image from PrivacyToolKit',
            onDone: () =>
                context.read<ImageResizeBloc>().add(const ImageResizeReset()),
          );
        } else if (state.status == ImageResizeStatus.previewSuccess && state.previewFile != null) {
          PreviewSheet.show(
            context,
            originalFile: state.inputFile!,
            previewFile: state.previewFile!,
            type: PreviewType.image,
          );
        } else if (state.status == ImageResizeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Resize failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Resize Image')),
        body: BlocBuilder<ImageResizeBloc, ImageResizeState>(
          builder: (context, state) {
            if (state.status == ImageResizeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Resizing image…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InputCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _DimensionFields(state: state),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: state.targetWidth != null && state.targetHeight != null
                                ? () => context
                                    .read<ImageResizeBloc>()
                                    .add(const ImageResizePreviewExecute())
                                : null,
                            icon: const Icon(Icons.visibility_rounded),
                            label: const Text('Preview'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: state.targetWidth != null && state.targetHeight != null
                                ? () => context
                                    .read<ImageResizeBloc>()
                                    .add(const ImageResizeExecute())
                                : null,
                            icon: const Icon(Icons.photo_size_select_large_rounded),
                            label: const Text('Resize'),
                          ),
                        ),
                      ],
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

class _InputCard extends StatelessWidget {
  const _InputCard({required this.state});
  final ImageResizeState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () =>
            context.read<ImageResizeBloc>().add(const ImageResizeFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        state.inputFile!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.inputFile!.path.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Original: ${state.originalWidth}×${state.originalHeight}',
                            style: TextStyle(
                                fontSize: 12, color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<ImageResizeBloc>()
                          .add(const ImageResizeFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.add_photo_alternate_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick an image',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _DimensionFields extends StatefulWidget {
  const _DimensionFields({required this.state});
  final ImageResizeState state;

  @override
  State<_DimensionFields> createState() => _DimensionFieldsState();
}

class _DimensionFieldsState extends State<_DimensionFields> {
  late final TextEditingController _wCtrl;
  late final TextEditingController _hCtrl;
  bool _updatingFromBloc = false;

  @override
  void initState() {
    super.initState();
    _wCtrl = TextEditingController(text: '${widget.state.targetWidth ?? ''}');
    _hCtrl = TextEditingController(text: '${widget.state.targetHeight ?? ''}');
  }

  @override
  void didUpdateWidget(_DimensionFields old) {
    super.didUpdateWidget(old);
    if (_updatingFromBloc) return;
    final w = '${widget.state.targetWidth ?? ''}';
    final h = '${widget.state.targetHeight ?? ''}';
    if (_wCtrl.text != w) _wCtrl.text = w;
    if (_hCtrl.text != h) _hCtrl.text = h;
  }

  @override
  void dispose() {
    _wCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isCustom = state.preset == ResizePreset.custom;
    final isEditable = state.preset != ResizePreset.indianPassport;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<ResizePreset>(
          value: state.preset,
          decoration: const InputDecoration(
            labelText: 'Resize Preset',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.aspect_ratio_rounded),
          ),
          items: const [
            DropdownMenuItem(
              value: ResizePreset.custom,
              child: Text('Custom (Pixels)'),
            ),
            DropdownMenuItem(
              value: ResizePreset.indianPassport,
              child: Text('Indian Passport (350 × 450 px)'),
            ),
            DropdownMenuItem(
              value: ResizePreset.square,
              child: Text('Square (1080 × 1080 px)'),
            ),
            DropdownMenuItem(
              value: ResizePreset.circle,
              child: Text('Circle (1080 × 1080 px)'),
            ),
          ],
          onChanged: (preset) {
            if (preset != null) {
              context.read<ImageResizeBloc>().add(ImageResizePresetChanged(preset));
            }
          },
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text('Target dimensions',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            if (isCustom)
              Row(
                children: [
                  const Text('Lock aspect ratio', style: TextStyle(fontSize: 13)),
                  Switch(
                    value: state.lockAspect,
                    onChanged: (_) => context
                        .read<ImageResizeBloc>()
                        .add(const ImageResizeLockAspectToggled()),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _wCtrl,
                enabled: isEditable,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Width (px)',
                  border: const OutlineInputBorder(),
                  helperText: !isEditable 
                      ? 'Fixed by preset' 
                      : (!isCustom ? 'Locked to 1:1 ratio' : null),
                ),
                onChanged: (v) {
                  final w = int.tryParse(v);
                  if (w != null && w > 0) {
                    _updatingFromBloc = true;
                    context.read<ImageResizeBloc>().add(ImageResizeWidthChanged(w));
                    _updatingFromBloc = false;
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                state.lockAspect ? Icons.link_rounded : Icons.link_off_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: isEditable ? 1.0 : 0.5),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _hCtrl,
                enabled: isEditable,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Height (px)',
                  border: const OutlineInputBorder(),
                  helperText: !isEditable 
                      ? 'Fixed by preset' 
                      : (!isCustom ? 'Locked to 1:1 ratio' : null),
                ),
                onChanged: (v) {
                  final h = int.tryParse(v);
                  if (h != null && h > 0) {
                    _updatingFromBloc = true;
                    context.read<ImageResizeBloc>().add(ImageResizeHeightChanged(h));
                    _updatingFromBloc = false;
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
