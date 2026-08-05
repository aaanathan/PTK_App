import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/features/home/bloc/home_bloc.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';
import 'package:ptk_app/shared/utils/app_router.dart';
import 'package:ptk_app/shared/widgets/feature_tile.dart';

class PdfToolsScreen extends StatelessWidget {
  const PdfToolsScreen({this.initialToolName, this.initialDocument, super.key});
  final String? initialToolName;
  final PdfDocument? initialDocument;

  @override
  Widget build(BuildContext context) {
    _PdfTool? initialTool;
    if (initialToolName != null) {
      try {
        initialTool = _PdfTool.values.firstWhere((e) => e.name == initialToolName);
      } catch (_) {}
    }

    return BlocProvider(
      create: (ctx) {
        final bloc = HomeBloc(repository: ctx.read<PdfRepository>());
        bloc.add(const HomeLoadRecent());
        if (initialDocument != null) {
          bloc.add(HomeFileLoaded(initialDocument!, pendingTool: initialTool));
        } else if (initialTool != null) {
          bloc.add(HomeFilePicked(pendingTool: initialTool));
        }
        return bloc;
      },
      child: const _PdfToolsView(),
    );
  }
}

class _PdfToolsView extends StatelessWidget {
  const _PdfToolsView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listener: (context, state) {
        if (state.status == HomeStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        if (state.openedDocument != null) {
          _showToolPicker(context, state.openedDocument!);
        }
      },
      builder: (context, state) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text('PDF Tools'),
            actions: [
              IconButton(
                icon: const Icon(Icons.folder_open_rounded),
                tooltip: 'Open PDF',
                onPressed: () =>
                    context.read<HomeBloc>().add(const HomeFilePicked()),
              ),
            ],
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                _ToolsSection(
                  onToolTap: (tool) => _handleToolTap(context, tool),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 96),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                context.read<HomeBloc>().add(const HomeFilePicked()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Open PDF'),
          ),
        );
      },
    );
  }

  void _handleToolTap(BuildContext context, _PdfTool tool) {
    // Tools that don't require a pre-selected PDF
    switch (tool) {
      case _PdfTool.merge:
        AppRouter.goMerge(context);
        return;
      case _PdfTool.rotate:
        AppRouter.goPdfRotate(context);
        return;
      case _PdfTool.protect:
        AppRouter.goPdfProtect(context);
        return;
      case _PdfTool.unlock:
        AppRouter.goPdfUnlock(context);
        return;
      case _PdfTool.pageNumbers:
        AppRouter.goPdfPageNumbers(context);
        return;
      case _PdfTool.watermark:
        AppRouter.goPdfWatermark(context);
        return;
      case _PdfTool.imageToPdf:
        AppRouter.goImageToPdf(context);
        return;
      default:
        break;
    }
    // Tools that require a pre-selected PDF
    context.read<HomeBloc>().add(HomeFilePicked(pendingTool: tool));
  }

  void _showToolPicker(BuildContext context, PdfDocument document) {
    final pendingTool = context.read<HomeBloc>().state.pendingTool;
    if (pendingTool is _PdfTool) {
      _routeToTool(context, document, pendingTool);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _ToolPickerSheet(
        document: document,
        onTool: (tool) {
          Navigator.of(context).pop();
          _routeToTool(context, document, tool);
        },
      ),
    );
  }

  void _routeToTool(BuildContext context, PdfDocument document, _PdfTool tool) {
    switch (tool) {
      case _PdfTool.merge:
        AppRouter.goMerge(context, document);
      case _PdfTool.split:
        AppRouter.goSplit(context, document);
      case _PdfTool.redact:
        AppRouter.goRedact(context, document);
      case _PdfTool.compress:
        AppRouter.goCompress(context, document);
      case _PdfTool.reorder:
        AppRouter.goReorder(context, document);
      case _PdfTool.pdfToWord:
        AppRouter.goPdfToWord(context, document);
      case _PdfTool.pdfToMd:
        AppRouter.goPdfToMd(context, document);
      case _PdfTool.pdfEdit:
        AppRouter.goPdfEdit(context, document);
      case _PdfTool.pdfToImage:
        AppRouter.goPdfToImage(context, document);
      // These open their own file picker — shouldn't reach here
      case _PdfTool.rotate:
        AppRouter.goPdfRotate(context);
      case _PdfTool.protect:
        AppRouter.goPdfProtect(context);
      case _PdfTool.unlock:
        AppRouter.goPdfUnlock(context);
      case _PdfTool.pageNumbers:
        AppRouter.goPdfPageNumbers(context);
      case _PdfTool.watermark:
        AppRouter.goPdfWatermark(context);
      case _PdfTool.imageToPdf:
        AppRouter.goImageToPdf(context);
    }
  }
}

enum _PdfTool {
  merge, split, redact, compress, reorder, pdfToWord, pdfToMd, pdfEdit,
  rotate, protect, unlock, pageNumbers, watermark, pdfToImage, imageToPdf,
}

class _ToolsSection extends StatelessWidget {
  const _ToolsSection({required this.onToolTap});
  final ValueChanged<_PdfTool> onToolTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tools = [
      (
        _PdfTool.merge,
        Icons.call_split_rounded,
        'Merge PDFs',
        'Combine multiple PDF files into one',
        colorScheme.primary,
      ),
      (
        _PdfTool.split,
        Icons.content_cut_rounded,
        'Split PDF',
        'Divide into individual pages or ranges',
        const Color(0xFF7C3AED),
      ),
      (
        _PdfTool.redact,
        Icons.visibility_off_rounded,
        'Redact',
        'Permanently remove sensitive content',
        const Color(0xFFDC2626),
      ),
      (
        _PdfTool.compress,
        Icons.compress_rounded,
        'Compress',
        'Reduce file size without losing quality',
        const Color(0xFF059669),
      ),
      (
        _PdfTool.reorder,
        Icons.swap_vert_rounded,
        'Reorder Pages',
        'Drag, delete or rotate individual pages',
        const Color(0xFFD97706),
      ),
      (
        _PdfTool.rotate,
        Icons.rotate_right_rounded,
        'Rotate Pages',
        'Rotate selected pages by 90, 180 or 270 degrees',
        const Color(0xFF0891B2),
      ),
      (
        _PdfTool.protect,
        Icons.lock_rounded,
        'Protect PDF',
        'Encrypt with AES-256 password protection',
        const Color(0xFFB45309),
      ),
      (
        _PdfTool.unlock,
        Icons.lock_open_rounded,
        'Unlock PDF',
        'Remove password from a protected PDF',
        const Color(0xFF6D28D9),
      ),
      (
        _PdfTool.pageNumbers,
        Icons.format_list_numbered_rounded,
        'Add Page Numbers',
        'Stamp page numbers in any position',
        const Color(0xFF0369A1),
      ),
      (
        _PdfTool.watermark,
        Icons.branding_watermark_rounded,
        'Add Watermark',
        'Overlay diagonal text watermark on all pages',
        const Color(0xFF7C3AED),
      ),
      (
        _PdfTool.pdfToImage,
        Icons.image_rounded,
        'PDF to Image',
        'Export each page as JPG or PNG',
        const Color(0xFF059669),
      ),
      (
        _PdfTool.imageToPdf,
        Icons.picture_as_pdf_rounded,
        'Images to PDF',
        'Combine images into a single PDF document',
        const Color(0xFF2563EB),
      ),
      (
        _PdfTool.pdfToWord,
        Icons.description_rounded,
        'PDF to Word',
        'Extract text into an editable .docx file',
        const Color(0xFF0369A1),
      ),
      (
        _PdfTool.pdfToMd,
        Icons.code_rounded,
        'PDF to Markdown',
        'Convert content to structured .md text',
        const Color(0xFF6D28D9),
      ),
      (
        _PdfTool.pdfEdit,
        Icons.edit_note_rounded,
        'Edit PDF',
        'Edit text in place, draw & add text notes',
        const Color(0xFFE11D48),
      ),
    ];

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      sliver: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, favState) {
          return SliverList.separated(
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemCount: tools.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Tools',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                );
              }
              final t = tools[index - 1];
              final toolId = switch (t.$1) {
                _PdfTool.merge => AppToolId.pdfMerge,
                _PdfTool.split => AppToolId.pdfSplit,
                _PdfTool.redact => AppToolId.pdfRedact,
                _PdfTool.compress => AppToolId.pdfCompress,
                _PdfTool.reorder => AppToolId.pdfReorder,
                _PdfTool.rotate => AppToolId.pdfRotate,
                _PdfTool.protect => AppToolId.pdfProtect,
                _PdfTool.unlock => AppToolId.pdfUnlock,
                _PdfTool.pageNumbers => AppToolId.pdfPageNumbers,
                _PdfTool.watermark => AppToolId.pdfWatermark,
                _PdfTool.pdfToImage => AppToolId.pdfToImage,
                _PdfTool.imageToPdf => AppToolId.imageToPdf,
                _PdfTool.pdfToWord => AppToolId.pdfToWord,
                _PdfTool.pdfToMd => AppToolId.pdfToMd,
                _PdfTool.pdfEdit => AppToolId.pdfEdit,
              };
              final isFav = favState.favoriteToolIds.contains(toolId.name);
              return FeatureTile(
                icon: t.$2,
                label: t.$3,
                description: t.$4,
                color: t.$5,
                isFavorite: isFav,
                onFavoriteTap: () {
                  context.read<FavoritesBloc>().add(ToggleFavorite(toolId.name));
                },
                onTap: () => onToolTap(t.$1),
              );
            },
          );
        },
      ),
    );
  }
}


class _ToolPickerSheet extends StatelessWidget {
  const _ToolPickerSheet({required this.document, required this.onTool});
  final PdfDocument document;
  final ValueChanged<_PdfTool> onTool;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tools = [
      (_PdfTool.merge, Icons.call_split_rounded, 'Merge', 'Combine with other PDFs', colorScheme.primary),
      (_PdfTool.split, Icons.content_cut_rounded, 'Split', 'Divide into smaller files', const Color(0xFF7C3AED)),
      (_PdfTool.redact, Icons.visibility_off_rounded, 'Redact', 'Permanently remove content', const Color(0xFFDC2626)),
      (_PdfTool.compress, Icons.compress_rounded, 'Compress', 'Reduce file size', const Color(0xFF059669)),
      (_PdfTool.reorder, Icons.swap_vert_rounded, 'Reorder / Edit Pages', 'Drag, delete, rotate pages', const Color(0xFFD97706)),
      (_PdfTool.pdfToWord, Icons.description_rounded, 'PDF to Word', 'Extract text into .docx', const Color(0xFF0369A1)),
      (_PdfTool.pdfToMd, Icons.code_rounded, 'PDF to Markdown', 'Convert to structured .md', const Color(0xFF6D28D9)),
      (_PdfTool.pdfEdit, Icons.edit_note_rounded, 'Edit PDF', 'Edit text in place, draw & notes', const Color(0xFFE11D48)),
    ];

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // File header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.picture_as_pdf_rounded,
                      color: colorScheme.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Choose a tool to apply',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: tools
                  .map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FeatureTile(
                        icon: t.$2,
                        label: t.$3,
                        description: t.$4,
                        color: t.$5,
                        onTap: () => onTool(t.$1),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
