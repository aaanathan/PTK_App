import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/image_to_pdf/bloc/image_to_pdf_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ImageToPdfScreen extends StatelessWidget {
  const ImageToPdfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ImageToPdfBloc(),
      child: const _ImageToPdfView(),
    );
  }
}

class _ImageToPdfView extends StatelessWidget {
  const _ImageToPdfView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageToPdfBloc, ImageToPdfState>(
      listener: (context, state) {
        if (state.status == ImageToPdfStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'PDF from PrivacyToolKit',
            onDone: () => context.read<ImageToPdfBloc>().add(const ImageToPdfReset()),
          );
        } else if (state.status == ImageToPdfStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to create PDF'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Images to PDF')),
        body: BlocBuilder<ImageToPdfBloc, ImageToPdfState>(
          builder: (context, state) {
            if (state.status == ImageToPdfStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Creating PDF…'),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: state.inputFiles.isEmpty
                      ? _EmptyState(
                          onAdd: () => context
                              .read<ImageToPdfBloc>()
                              .add(const ImageToPdfFilesAdded()),
                        )
                      : _ImageList(state: state),
                ),
                _BottomBar(state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_rounded, size: 56, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            'No images selected',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to add images',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Images'),
          ),
        ],
      ),
    );
  }
}

class _ImageList extends StatelessWidget {
  const _ImageList({required this.state});
  final ImageToPdfState state;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      itemCount: state.inputFiles.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final file = state.inputFiles[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                file,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              file.path.split('/').last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Text(
              'Page ${index + 1}',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.remove_circle_outline_rounded),
              color: Theme.of(context).colorScheme.error,
              onPressed: () =>
                  context.read<ImageToPdfBloc>().add(ImageToPdfFileRemoved(index)),
            ),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state});
  final ImageToPdfState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.hasInput) ...[
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<ImageToPdfBloc>().add(const ImageToPdfFilesAdded()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add More Images'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: state.canExecute
                  ? () => context.read<ImageToPdfBloc>().add(const ImageToPdfExecute())
                  : null,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text('Create PDF (${state.inputFiles.length} images)'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
          ],
        ],
      ),
    );
  }
}
