import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/compression_level.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/features/compress/bloc/compress_bloc.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class CompressScreen extends StatelessWidget {
  const CompressScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => CompressBloc(
        document: document,
        repository: ctx.read<PdfRepository>(),
        engine: SyncfusionPdfEngine(),
      ),
      child: const _CompressView(),
    );
  }
}

class _CompressView extends StatelessWidget {
  const _CompressView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<CompressBloc, CompressState>(
      listener: (context, state) {
        if (state.status == CompressStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            onDone: () => Navigator.of(context).pop(),
          );
        } else if (state.status == CompressStatus.previewSuccess && state.previewFile != null) {
          PreviewSheet.show(
            context,
            originalFile: state.document.file,
            previewFile: state.previewFile!,
            type: PreviewType.pdf,
          );
        } else if (state.status == CompressStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Compression failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<CompressBloc, CompressState>(
            buildWhen: (prev, next) => false,
            builder: (ctx, state) => Text(
              'Compress: ${state.document.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        body: BlocBuilder<CompressBloc, CompressState>(
          builder: (context, state) {
            if (state.status == CompressStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Compressing PDF…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FileSizeCard(
                    label: 'Original',
                    sizeBytes: state.document.fileSizeBytes,
                    icon: Icons.picture_as_pdf_rounded,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 12),
                  Text('Quality preset', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...CompressionLevel.values.map((level) => _LevelTile(
                        level: level,
                        selected: state.level == level,
                        onTap: () => context
                            .read<CompressBloc>()
                            .add(CompressLevelChanged(level)),
                      )),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: state.status != CompressStatus.processing
                              ? () => context
                                  .read<CompressBloc>()
                                  .add(const CompressPreviewExecute())
                              : null,
                          icon: const Icon(Icons.visibility_rounded),
                          label: const Text('Preview'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: state.status != CompressStatus.processing
                              ? () => context.read<CompressBloc>().add(const CompressExecute())
                              : null,
                          icon: const Icon(Icons.compress_rounded),
                          label: const Text('Compress'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FileSizeCard extends StatelessWidget {
  const _FileSizeCard({
    required this.label,
    required this.sizeBytes,
    required this.icon,
    required this.color,
  });

  final String label;
  final int sizeBytes;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mb = (sizeBytes / (1024 * 1024)).toStringAsFixed(2);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  '$mb MB',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final CompressionLevel level;
  final bool selected;
  final VoidCallback onTap;

  String get _description => switch (level) {
        CompressionLevel.high => 'Minimal compression — best visual quality',
        CompressionLevel.balanced => 'Balanced size/quality trade-off',
        CompressionLevel.small => 'Maximum compression — smallest file size',
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? colorScheme.primaryContainer : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        title: Text(
          level.label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.onPrimaryContainer : null,
          ),
        ),
        subtitle: Text(
          _description,
          style: TextStyle(
            color: selected
                ? colorScheme.onPrimaryContainer.withValues(alpha: 0.8)
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
