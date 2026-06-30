import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/pdf_watermark/bloc/pdf_watermark_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfWatermarkScreen extends StatelessWidget {
  const PdfWatermarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfWatermarkBloc(),
      child: const _PdfWatermarkView(),
    );
  }
}

class _PdfWatermarkView extends StatelessWidget {
  const _PdfWatermarkView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfWatermarkBloc, PdfWatermarkState>(
      listener: (context, state) {
        if (state.status == PdfWatermarkStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Watermarked PDF from PrivacyToolKit',
            onDone: () => context.read<PdfWatermarkBloc>().add(const PdfWatermarkReset()),
          );
        } else if (state.status == PdfWatermarkStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Watermark failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add PDF Watermark')),
        body: BlocBuilder<PdfWatermarkBloc, PdfWatermarkState>(
          builder: (context, state) {
            if (state.status == PdfWatermarkStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Adding watermark…'),
                  ],
                ),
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
                    _WatermarkTextField(state: state),
                    const SizedBox(height: 20),
                    _OpacitySlider(state: state),
                    const SizedBox(height: 20),
                    _FontSizeSlider(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context
                              .read<PdfWatermarkBloc>()
                              .add(const PdfWatermarkExecute())
                          : null,
                      icon: const Icon(Icons.water_rounded),
                      label: const Text('Add Watermark'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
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

class _FileCard extends StatelessWidget {
  const _FileCard({required this.state});
  final PdfWatermarkState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<PdfWatermarkBloc>().add(const PdfWatermarkFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.picture_as_pdf_rounded, color: colorScheme.primary),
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
                      onPressed: () =>
                          context.read<PdfWatermarkBloc>().add(const PdfWatermarkFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick a PDF',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _WatermarkTextField extends StatefulWidget {
  const _WatermarkTextField({required this.state});
  final PdfWatermarkState state;

  @override
  State<_WatermarkTextField> createState() => _WatermarkTextFieldState();
}

class _WatermarkTextFieldState extends State<_WatermarkTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.watermarkText);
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
        Text(
          'Watermark Text',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          onChanged: (v) =>
              context.read<PdfWatermarkBloc>().add(PdfWatermarkTextChanged(v)),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'e.g. CONFIDENTIAL',
          ),
        ),
      ],
    );
  }
}

class _OpacitySlider extends StatelessWidget {
  const _OpacitySlider({required this.state});
  final PdfWatermarkState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Opacity',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              '${(state.opacity * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.opacity,
          min: 0.1,
          max: 0.9,
          divisions: 8,
          label: '${(state.opacity * 100).round()}%',
          onChanged: (v) =>
              context.read<PdfWatermarkBloc>().add(PdfWatermarkOpacityChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtle',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            Text(
              'Prominent',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _FontSizeSlider extends StatelessWidget {
  const _FontSizeSlider({required this.state});
  final PdfWatermarkState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Font Size',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              '${state.fontSize.round()}pt',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: state.fontSize,
          min: 20,
          max: 100,
          divisions: 16,
          label: '${state.fontSize.round()}pt',
          onChanged: (v) =>
              context.read<PdfWatermarkBloc>().add(PdfWatermarkFontSizeChanged(v)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Small',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            Text(
              'Large',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
