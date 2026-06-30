import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/pdf_page_numbers/bloc/pdf_page_numbers_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfPageNumbersScreen extends StatelessWidget {
  const PdfPageNumbersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfPageNumbersBloc(),
      child: const _PdfPageNumbersView(),
    );
  }
}

class _PdfPageNumbersView extends StatelessWidget {
  const _PdfPageNumbersView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfPageNumbersBloc, PdfPageNumbersState>(
      listener: (context, state) {
        if (state.status == PdfPageNumbersStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Numbered PDF from PrivacyToolKit',
            onDone: () =>
                context.read<PdfPageNumbersBloc>().add(const PdfPageNumbersReset()),
          );
        } else if (state.status == PdfPageNumbersStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to add page numbers'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Page Numbers')),
        body: BlocBuilder<PdfPageNumbersBloc, PdfPageNumbersState>(
          builder: (context, state) {
            if (state.status == PdfPageNumbersStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Adding page numbers…'),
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
                    _PositionPicker(state: state),
                    const SizedBox(height: 20),
                    _FontSizeSlider(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<PdfPageNumbersBloc>().add(const PdfPageNumbersExecute()),
                      icon: const Icon(Icons.format_list_numbered_rounded),
                      label: const Text('Add Page Numbers'),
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
  final PdfPageNumbersState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () =>
            context.read<PdfPageNumbersBloc>().add(const PdfPageNumbersFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.hasInput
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
                      onPressed: () => context
                          .read<PdfPageNumbersBloc>()
                          .add(const PdfPageNumbersFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded, size: 40, color: colorScheme.onSurfaceVariant),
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

class _PositionPicker extends StatelessWidget {
  const _PositionPicker({required this.state});
  final PdfPageNumbersState state;

  static const _positions = [
    (PageNumberPosition.topLeft, 'Top Left'),
    (PageNumberPosition.topCenter, 'Top Center'),
    (PageNumberPosition.topRight, 'Top Right'),
    (PageNumberPosition.bottomLeft, 'Bottom Left'),
    (PageNumberPosition.bottomCenter, 'Bottom Center'),
    (PageNumberPosition.bottomRight, 'Bottom Right'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Position',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _positions.map((entry) {
            return ChoiceChip(
              label: Text(entry.$2),
              selected: state.position == entry.$1,
              onSelected: (_) => context
                  .read<PdfPageNumbersBloc>()
                  .add(PdfPageNumbersPositionChanged(entry.$1)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _FontSizeSlider extends StatelessWidget {
  const _FontSizeSlider({required this.state});
  final PdfPageNumbersState state;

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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text('${state.fontSize.round()} pt'),
          ],
        ),
        Slider(
          value: state.fontSize,
          min: 6,
          max: 16,
          divisions: 10,
          onChanged: (v) => context
              .read<PdfPageNumbersBloc>()
              .add(PdfPageNumbersFontSizeChanged(v)),
        ),
      ],
    );
  }
}
