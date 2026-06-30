import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/pdf_to_md/bloc/pdf_to_md_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfToMdScreen extends StatelessWidget {
  const PdfToMdScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfToMdBloc(document: document),
      child: const _PdfToMdView(),
    );
  }
}

class _PdfToMdView extends StatelessWidget {
  const _PdfToMdView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfToMdBloc, PdfToMdState>(
      listener: (context, state) {
        if (state.status == PdfToMdStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Markdown from PrivacyToolKit',
            onDone: () => Navigator.of(context).pop(),
          );
        } else if (state.status == PdfToMdStatus.failure) {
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
          title: const Text('PDF to Markdown'),
        ),
        body: BlocBuilder<PdfToMdBloc, PdfToMdState>(
          builder: (context, state) {
            if (state.status == PdfToMdStatus.processing) {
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
  final PdfToMdState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    const mdColor = Color(0xFF6D28D9);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input file card
          _FileInfoCard(document: state.document, color: mdColor),
          const SizedBox(height: 20),

          // Output details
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
                  icon: Icons.code_rounded,
                  color: Color(0xFF6D28D9),
                  label: '.md file',
                  value: 'Markdown format — open in any text editor',
                ),
                Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                const _OutputDetail(
                  icon: Icons.title_rounded,
                  color: Color(0xFF2563EB),
                  label: 'Structure',
                  value: 'Document title + per-page ## headings',
                ),
                Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                const _OutputDetail(
                  icon: Icons.auto_awesome_rounded,
                  color: Color(0xFF059669),
                  label: 'Smart headings',
                  value: 'Short ALL-CAPS lines promoted to ### sub-headings',
                ),
              ],
            ),
          ),

          // Markdown preview
          const SizedBox(height: 20),
          Text('Preview structure', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _MarkdownPreview(docName: state.document.name, pageCount: state.document.pageCount),

          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Text-only conversion. Images, tables and formatting are not preserved. '
                    'Scanned PDFs without embedded text will produce empty pages.',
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
              onPressed: () => context.read<PdfToMdBloc>().add(const PdfToMdExecute()),
              icon: const Icon(Icons.code_rounded),
              label: const Text('Convert to Markdown'),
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
            'Building Markdown document',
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
  const _FileInfoCard({required this.document, required this.color});
  final PdfDocument document;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.picture_as_pdf_rounded, color: color, size: 24),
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

class _MarkdownPreview extends StatelessWidget {
  const _MarkdownPreview({required this.docName, required this.pageCount});
  final String docName;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MdLine('# $docName', const Color(0xFF1D4ED8), FontWeight.w800, 15),
          const SizedBox(height: 4),
          _MdLine('> Converted from PDF · $pageCount pages', Colors.grey, FontWeight.normal, 12),
          const SizedBox(height: 6),
          _MdLine('---', Colors.grey.shade400, FontWeight.normal, 12),
          const SizedBox(height: 6),
          const _MdLine('## Page 1', Color(0xFF6D28D9), FontWeight.w700, 13),
          const SizedBox(height: 4),
          const _MdLine('Extracted text content…', Colors.black87, FontWeight.normal, 12),
          const SizedBox(height: 6),
          _MdLine('---', Colors.grey.shade400, FontWeight.normal, 12),
          const SizedBox(height: 4),
          const _MdLine('## Page 2  ···', Color(0xFF6D28D9), FontWeight.w700, 13),
        ],
      ),
    );
  }
}

class _MdLine extends StatelessWidget {
  const _MdLine(this.text, this.color, this.weight, this.size);
  final String text;
  final Color color;
  final FontWeight weight;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: size,
          color: color,
          fontWeight: weight,
          height: 1.4,
        ),
      );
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
