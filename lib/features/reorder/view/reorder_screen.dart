import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/features/reorder/bloc/reorder_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ReorderScreen extends StatelessWidget {
  const ReorderScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ReorderBloc(
        document: document,
        repository: ctx.read<PdfRepository>(),
        engine: SyncfusionPdfEngine(),
      ),
      child: const _ReorderView(),
    );
  }
}

class _ReorderView extends StatelessWidget {
  const _ReorderView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReorderBloc, ReorderState>(
      listener: (context, state) {
        if (state.status == ReorderStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            onDone: () => Navigator.of(context).pop(),
          );
        } else if (state.status == ReorderStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Operation failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<ReorderBloc, ReorderState>(
            buildWhen: (prev, next) => false,
            builder: (ctx, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.document.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${state.document.pageCount} pages',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            BlocBuilder<ReorderBloc, ReorderState>(
              buildWhen: (p, c) => p.status != c.status || p.isModified != c.isModified,
              builder: (context, state) {
                if (state.status == ReorderStatus.processing) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return TextButton(
                  onPressed: state.isModified
                      ? () => context.read<ReorderBloc>().add(const ReorderExecute())
                      : null,
                  child: const Text('Apply'),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<ReorderBloc, ReorderState>(
          builder: (context, state) {
            if (state.status == ReorderStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Applying changes…'),
                  ],
                ),
              );
            }

            return Column(
              children: [
                _InfoBanner(state: state),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    onReorder: (oldIndex, newIndex) {
                      if (newIndex > oldIndex) newIndex--;
                      context.read<ReorderBloc>().add(
                            ReorderPagesReordered(
                              oldIndex: oldIndex,
                              newIndex: newIndex,
                            ),
                          );
                    },
                    itemCount: state.pageOrder.length,
                    itemBuilder: (context, index) {
                      final pageNum = state.pageOrder[index];
                      final rotation = state.pendingRotations[pageNum] ?? 0;
                      return _PageTile(
                        key: ValueKey('page_$pageNum'),
                        index: index,
                        pageNum: pageNum,
                        rotation: rotation,
                        onDelete: state.pageOrder.length > 1
                            ? () => context
                                .read<ReorderBloc>()
                                .add(ReorderPagesDeleted(index))
                            : null,
                        onRotate: () => context
                            .read<ReorderBloc>()
                            .add(ReorderPagesRotated(index)),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.state});
  final ReorderState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final deletedCount = state.document.pageCount - state.pageOrder.length;
    final rotatedCount = state.pendingRotations.values.where((r) => r != 0).length;

    final parts = <String>[
      '${state.pageOrder.length} pages',
      if (deletedCount > 0) '$deletedCount deleted',
      if (rotatedCount > 0) '$rotatedCount rotated',
    ];

    return Container(
      width: double.infinity,
      color: colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        '${parts.join(' · ')}  — drag to reorder',
        style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.index,
    required this.pageNum,
    required this.rotation,
    required this.onRotate,
    this.onDelete,
    super.key,
  });

  final int index;
  final int pageNum;
  final int rotation;
  final VoidCallback onRotate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Transform.rotate(
          angle: rotation * 3.14159 / 180,
          child: Container(
            width: 36,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                '$pageNum',
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
        title: Text('Page $pageNum'),
        subtitle: rotation != 0 ? Text('Rotated $rotation°') : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.rotate_right_rounded, size: 20),
              tooltip: 'Rotate 90°',
              onPressed: onRotate,
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                tooltip: 'Delete page',
                color: colorScheme.error,
                onPressed: onDelete,
              ),
            const Icon(Icons.drag_handle_rounded),
          ],
        ),
      ),
    );
  }
}
