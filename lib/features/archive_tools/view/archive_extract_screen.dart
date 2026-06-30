import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/archive_tools/bloc/archive_extract_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class ArchiveExtractScreen extends StatelessWidget {
  const ArchiveExtractScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ArchiveExtractBloc(),
      child: const _ArchiveExtractView(),
    );
  }
}

class _ArchiveExtractView extends StatelessWidget {
  const _ArchiveExtractView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ArchiveExtractBloc, ArchiveExtractState>(
      listener: (context, state) {
        if (state.status == ArchiveExtractStatus.success && state.outputFiles.isNotEmpty) {
          ResultSheet.show(
            context,
            outputFiles: state.outputFiles,
            subject: 'Extracted files from PrivacyToolKit',
            onDone: () => context.read<ArchiveExtractBloc>().add(const ArchiveExtractReset()),
          );
        } else if (state.status == ArchiveExtractStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Extraction failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Extract Archive')),
        body: BlocBuilder<ArchiveExtractBloc, ArchiveExtractState>(
          builder: (context, state) {
            if (state.status == ArchiveExtractStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Extracting…'),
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
                  if (state.hasInput && state.contents.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Contents (${state.contents.length} files)',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    _ContentsList(contents: state.contents),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<ArchiveExtractBloc>().add(const ArchiveExtractExecute()),
                      icon: const Icon(Icons.unarchive_rounded),
                      label: const Text('Extract All Files'),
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
  final ArchiveExtractState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () =>
            context.read<ArchiveExtractBloc>().add(const ArchiveExtractFilePicked()),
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
                        color: const Color(0xFF0891B2).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.folder_zip_rounded, color: Color(0xFF0891B2)),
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
                            '${state.contents.length} files inside',
                            style: TextStyle(
                                fontSize: 12, color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<ArchiveExtractBloc>()
                          .add(const ArchiveExtractFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.folder_zip_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick an archive (ZIP, TAR, GZ)',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ContentsList extends StatelessWidget {
  const _ContentsList({required this.contents});
  final List<String> contents;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayItems = contents.take(20).toList();
    return Column(
      children: [
        ...displayItems.map(
          (name) => ListTile(
            dense: true,
            leading: Icon(Icons.insert_drive_file_rounded,
                size: 18, color: colorScheme.onSurfaceVariant),
            title: Text(name, style: const TextStyle(fontSize: 13)),
          ),
        ),
        if (contents.length > 20)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '… and ${contents.length - 20} more',
              style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
