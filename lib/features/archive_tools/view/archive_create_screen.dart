import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/archive_tools/bloc/archive_create_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ArchiveCreateScreen extends StatelessWidget {
  const ArchiveCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ArchiveCreateBloc(),
      child: const _ArchiveCreateView(),
    );
  }
}

class _ArchiveCreateView extends StatelessWidget {
  const _ArchiveCreateView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ArchiveCreateBloc, ArchiveCreateState>(
      listener: (context, state) {
        if (state.status == ArchiveCreateStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Archive from PrivacyToolKit',
            onDone: () => context.read<ArchiveCreateBloc>().add(const ArchiveCreateReset()),
          );
        } else if (state.status == ArchiveCreateStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to create archive'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Create ZIP Archive')),
        body: BlocBuilder<ArchiveCreateBloc, ArchiveCreateState>(
          builder: (context, state) {
            if (state.status == ArchiveCreateStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Creating archive…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NameField(),
                  const SizedBox(height: 16),
                  Text(
                    'Files (${state.inputFiles.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  if (state.inputFiles.isEmpty)
                    _EmptyFilesCard()
                  else
                    _FileList(state: state),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.read<ArchiveCreateBloc>().add(const ArchiveCreateFilesAdded()),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Files'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.canExecute
                        ? () =>
                            context.read<ArchiveCreateBloc>().add(const ArchiveCreateExecute())
                        : null,
                    icon: const Icon(Icons.folder_zip_rounded),
                    label: const Text('Create ZIP'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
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

class _NameField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: (v) =>
          context.read<ArchiveCreateBloc>().add(ArchiveCreateArchiveNameChanged(v)),
      decoration: const InputDecoration(
        labelText: 'Archive Name (optional)',
        hintText: 'my_archive',
        border: OutlineInputBorder(),
        suffixText: '.zip',
      ),
    );
  }
}

class _EmptyFilesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.folder_open_rounded, size: 40, color: colorScheme.onSurfaceVariant),
              const SizedBox(height: 8),
              Text('No files added yet',
                  style: TextStyle(color: colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileList extends StatelessWidget {
  const _FileList({required this.state});
  final ArchiveCreateState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: state.inputFiles.asMap().entries.map((entry) {
        final file = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            leading: Icon(Icons.insert_drive_file_rounded, color: colorScheme.primary),
            title: Text(
              file.path.split('/').last,
              style: const TextStyle(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => context
                  .read<ArchiveCreateBloc>()
                  .add(ArchiveCreateFileRemoved(entry.key)),
            ),
          ),
        );
      }).toList(),
    );
  }
}
