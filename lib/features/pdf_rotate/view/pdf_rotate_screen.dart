import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/pdf_rotate/bloc/pdf_rotate_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfRotateScreen extends StatelessWidget {
  const PdfRotateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfRotateBloc(),
      child: const _PdfRotateView(),
    );
  }
}

class _PdfRotateView extends StatelessWidget {
  const _PdfRotateView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfRotateBloc, PdfRotateState>(
      listener: (context, state) {
        if (state.status == PdfRotateStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Rotated PDF from PrivacyToolKit',
            onDone: () => context.read<PdfRotateBloc>().add(const PdfRotateReset()),
          );
        } else if (state.status == PdfRotateStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Rotation failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Rotate PDF Pages')),
        body: BlocBuilder<PdfRotateBloc, PdfRotateState>(
          builder: (context, state) {
            if (state.status == PdfRotateStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Rotating pages…'),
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
                    _AngleSelector(state: state),
                    const SizedBox(height: 20),
                    _PageSelector(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context.read<PdfRotateBloc>().add(const PdfRotateExecute())
                          : null,
                      icon: const Icon(Icons.rotate_right_rounded),
                      label: const Text('Rotate Pages'),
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
  final PdfRotateState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<PdfRotateBloc>().add(const PdfRotateFilePicked()),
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
                          Text(
                            '${state.pageCount} pages',
                            style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<PdfRotateBloc>().add(const PdfRotateFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick a PDF', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AngleSelector extends StatelessWidget {
  const _AngleSelector({required this.state});
  final PdfRotateState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rotation Angle',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [90, 180, 270].map((angle) {
            final selected = state.rotationAngle == angle;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('$angle°'),
                  selected: selected,
                  onSelected: (_) =>
                      context.read<PdfRotateBloc>().add(PdfRotateAngleChanged(angle)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PageSelector extends StatelessWidget {
  const _PageSelector({required this.state});
  final PdfRotateState state;

  @override
  Widget build(BuildContext context) {
    final allSelected = state.selectedPages.length == state.pageCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pages (${state.selectedPages.length}/${state.pageCount} selected)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextButton(
              onPressed: () =>
                  context.read<PdfRotateBloc>().add(const PdfRotateSelectAll()),
              child: Text(allSelected ? 'Deselect All' : 'Select All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(state.pageCount, (i) {
            final selected = state.selectedPages.contains(i);
            return FilterChip(
              label: Text('${i + 1}'),
              selected: selected,
              onSelected: (_) =>
                  context.read<PdfRotateBloc>().add(PdfRotatePageToggled(i)),
            );
          }),
        ),
      ],
    );
  }
}
