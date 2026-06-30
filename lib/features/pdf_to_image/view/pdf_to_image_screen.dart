import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/pdf_to_image/bloc/pdf_to_image_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfToImageScreen extends StatelessWidget {
  const PdfToImageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfToImageBloc(),
      child: const _PdfToImageView(),
    );
  }
}

class _PdfToImageView extends StatelessWidget {
  const _PdfToImageView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfToImageBloc, PdfToImageState>(
      listener: (context, state) {
        if (state.status == PdfToImageStatus.success && state.outputFiles.isNotEmpty) {
          ResultSheet.show(
            context,
            outputFiles: state.outputFiles,
            subject: 'Images from PrivacyToolKit',
            onDone: () => context.read<PdfToImageBloc>().add(const PdfToImageReset()),
          );
        } else if (state.status == PdfToImageStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Export failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('PDF to Image')),
        body: BlocBuilder<PdfToImageBloc, PdfToImageState>(
          builder: (context, state) {
            if (state.status == PdfToImageStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Exporting pages…'),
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
                    _FormatSelector(state: state),
                    const SizedBox(height: 20),
                    _DpiSelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context
                              .read<PdfToImageBloc>()
                              .add(const PdfToImageExecute())
                          : null,
                      icon: const Icon(Icons.image_rounded),
                      label: Text(
                        state.pageCount > 0
                            ? 'Export ${state.pageCount} Pages'
                            : 'Export Pages',
                      ),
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
  final PdfToImageState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<PdfToImageBloc>().add(const PdfToImageFilePicked()),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.inputFile!.path.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (state.pageCount > 0)
                            Text(
                              '${state.pageCount} pages',
                              style: TextStyle(
                                  fontSize: 12, color: colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<PdfToImageBloc>().add(const PdfToImageFilePicked()),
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

class _FormatSelector extends StatelessWidget {
  const _FormatSelector({required this.state});
  final PdfToImageState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Output Format',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final fmt in ['jpg', 'png'])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(fmt.toUpperCase()),
                  selected: state.format == fmt,
                  onSelected: (_) =>
                      context.read<PdfToImageBloc>().add(PdfToImageFormatChanged(fmt)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DpiSelector extends StatelessWidget {
  const _DpiSelector({required this.state});
  final PdfToImageState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resolution (DPI)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [72, 96, 150, 300].map((dpi) {
            final selected = state.dpi == dpi;
            return ChoiceChip(
              label: Text('$dpi'),
              selected: selected,
              onSelected: (_) =>
                  context.read<PdfToImageBloc>().add(PdfToImageDpiChanged(dpi)),
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        Text(
          '72 = screen quality · 150 = standard · 300 = print quality',
          style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
