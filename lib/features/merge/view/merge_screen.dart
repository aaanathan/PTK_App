import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/features/merge/bloc/merge_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class MergeScreen extends StatelessWidget {
  const MergeScreen({super.key, this.initialDocument});
  final PdfDocument? initialDocument;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => MergeBloc(
        repository: ctx.read<PdfRepository>(),
        engine: SyncfusionPdfEngine(),
        initialDocument: initialDocument,
      ),
      child: const _MergeView(),
    );
  }
}

class _MergeView extends StatelessWidget {
  const _MergeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<MergeBloc, MergeState>(
      listener: (context, state) {
        if (state.status == MergeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            onSave: () {
              context.read<MergeBloc>().add(const MergeReset());
              Navigator.of(context).pop();
            },
            onDone: () {
              context.read<MergeBloc>().add(const MergeReset());
              Navigator.of(context).pop();
            },
          );
        } else if (state.status == MergeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Merge failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Merge PDFs'),
          actions: [
            BlocBuilder<MergeBloc, MergeState>(
              buildWhen: (p, c) => p.documents != c.documents,
              builder: (context, state) => state.documents.isNotEmpty
                  ? TextButton(
                      onPressed: () =>
                          context.read<MergeBloc>().add(const MergeExecute()),
                      child: const Text('Merge'),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        body: BlocBuilder<MergeBloc, MergeState>(
          builder: (context, state) {
            if (state.status == MergeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Merging PDFs…'),
                  ],
                ),
              );
            }

            if (state.documents.isEmpty) {
              return _EmptyMergeState(
                onAdd: () =>
                    context.read<MergeBloc>().add(const MergeAddDocuments()),
              );
            }

            return Column(
              children: [
                _MergeSummaryBanner(state: state),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    onReorder: (oldIndex, newIndex) {
                      if (newIndex > oldIndex) newIndex--;
                      context.read<MergeBloc>().add(
                            MergeReorderDocuments(
                              oldIndex: oldIndex,
                              newIndex: newIndex,
                            ),
                          );
                    },
                    itemCount: state.documents.length,
                    itemBuilder: (context, index) {
                      final doc = state.documents[index];
                      return _MergeDocTile(
                        key: ValueKey(doc.id),
                        doc: doc,
                        index: index,
                        onRemove: () => context
                            .read<MergeBloc>()
                            .add(MergeRemoveDocument(index)),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: BlocBuilder<MergeBloc, MergeState>(
          buildWhen: (p, c) => p.documents != c.documents || p.status != c.status,
          builder: (context, state) {
            if (state.status == MergeStatus.processing) return const SizedBox.shrink();
            return FloatingActionButton.extended(
              onPressed: () =>
                  context.read<MergeBloc>().add(const MergeAddDocuments()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add PDFs'),
            );
          },
        ),
      ),
    );
  }
}

class _MergeSummaryBanner extends StatelessWidget {
  const _MergeSummaryBanner({required this.state});
  final MergeState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        '${state.documents.length} files · ${state.totalPageCount} pages total — drag to reorder',
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MergeDocTile extends StatelessWidget {
  const _MergeDocTile({
    required this.doc,
    required this.index,
    required this.onRemove,
    super.key,
  });

  final PdfDocument doc;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            '${index + 1}',
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${doc.pageCount} pages · ${doc.fileSizeMb} MB'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: onRemove,
              color: colorScheme.error,
            ),
            const Icon(Icons.drag_handle_rounded),
          ],
        ),
      ),
    );
  }
}

class _EmptyMergeState extends StatelessWidget {
  const _EmptyMergeState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.call_split_rounded,
              size: 72,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text('No PDFs added yet',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "Add PDFs" to pick two or more files. Drag tiles to set merge order.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add PDFs'),
            ),
          ],
        ),
      ),
    );
  }
}
