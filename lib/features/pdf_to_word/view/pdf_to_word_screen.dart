import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/pdf_to_word/bloc/pdf_to_word_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfToWordScreen extends StatelessWidget {
  const PdfToWordScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfToWordBloc(document: document),
      child: const _PdfToWordView(),
    );
  }
}

class _PdfToWordView extends StatelessWidget {
  const _PdfToWordView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfToWordBloc, PdfToWordState>(
      listener: (context, state) {
        if (state.status == PdfToWordStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Word document from PrivacyToolKit',
            onDone: () => Navigator.of(context).pop(),
          );
        } else if (state.status == PdfToWordStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Conversion failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PDF to Word'),
        ),
        body: BlocBuilder<PdfToWordBloc, PdfToWordState>(
          builder: (context, state) {
            if (state.status == PdfToWordStatus.processing) {
              return const _ProcessingView();
            }
            return _IdleView(state: state);
          },
        ),
      ),
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.state});
  final PdfToWordState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input file card
          _FileInfoCard(document: state.document),
          const SizedBox(height: 20),

          // What to expect
          Text('Output', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Column(
              children: [
                const _OutputDetail(
                  icon: Icons.description_rounded,
                  color: Color(0xFF2563EB),
                  label: '.docx file',
                  value: 'Microsoft Word format',
                ),
                Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                _OutputDetail(
                  icon: Icons.layers_rounded,
                  color: const Color(0xFF7C3AED),
                  label: 'Pages',
                  value: '${state.document.pageCount} page${state.document.pageCount == 1 ? '' : 's'} → separate sections',
                ),
                Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                const _OutputDetail(
                  icon: Icons.text_fields_rounded,
                  color: Color(0xFF059669),
                  label: 'Content',
                  value: 'Extracted text with page headings',
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          // Limitation note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Text-only conversion. Scanned PDFs without embedded text will produce empty pages.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.read<PdfToWordBloc>().add(const PdfToWordExecute()),
              icon: const Icon(Icons.description_rounded),
              label: const Text('Convert to Word'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text('Extracting text…', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Building Word document',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _FileInfoCard extends StatelessWidget {
  const _FileInfoCard({required this.document});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2563EB).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF2563EB), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${document.pageCount} pages · ${document.fileSizeMb} MB',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OutputDetail extends StatelessWidget {
  const _OutputDetail({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
              Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
