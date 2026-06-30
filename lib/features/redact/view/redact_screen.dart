import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/redaction_region.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/features/redact/bloc/redact_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class RedactScreen extends StatelessWidget {
  const RedactScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => RedactBloc(
        document: document,
        repository: ctx.read<PdfRepository>(),
        engine: SyncfusionPdfEngine(),
      ),
      child: const _RedactView(),
    );
  }
}

class _RedactView extends StatelessWidget {
  const _RedactView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<RedactBloc, RedactState>(
      listener: (context, state) {
        if (state.status == RedactStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            onDone: () => Navigator.of(context).pop(),
          );
        } else if (state.status == RedactStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Redaction failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<RedactBloc, RedactState>(
            buildWhen: (prev, next) => false,
            builder: (ctx, state) => Text(
              'Redact: ${state.document.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            BlocBuilder<RedactBloc, RedactState>(
              buildWhen: (p, c) => p.status != c.status || p.regions.length != c.regions.length,
              builder: (context, state) {
                if (state.status == RedactStatus.processing) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return TextButton(
                  onPressed: state.regions.isNotEmpty
                      ? () => context.read<RedactBloc>().add(const RedactExecute())
                      : null,
                  child: Text('Apply (${state.regions.length})'),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<RedactBloc, RedactState>(
          builder: (context, state) => Column(
            children: [
              _ModeTab(mode: state.mode),
              const Divider(height: 1),
              Expanded(
                child: state.mode == RedactMode.text
                    ? _TextRedactPanel(state: state)
                    : _RegionRedactPanel(state: state),
              ),
              if (state.regions.isNotEmpty) _RegionList(regions: state.regions),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({required this.mode});
  final RedactMode mode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SegmentedButton<RedactMode>(
        segments: const [
          ButtonSegment(
            value: RedactMode.text,
            icon: Icon(Icons.text_fields_rounded),
            label: Text('Text Search'),
          ),
          ButtonSegment(
            value: RedactMode.region,
            icon: Icon(Icons.crop_rounded),
            label: Text('Draw Region'),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (s) =>
            context.read<RedactBloc>().add(RedactModeChanged(s.first)),
      ),
    );
  }
}

class _TextRedactPanel extends StatefulWidget {
  const _TextRedactPanel({required this.state});
  final RedactState state;

  @override
  State<_TextRedactPanel> createState() => _TextRedactPanelState();
}

class _TextRedactPanelState extends State<_TextRedactPanel> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.state.searchText);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addTextRegion() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    for (var page = 1; page <= widget.state.document.pageCount; page++) {
      context.read<RedactBloc>().add(
            RedactRegionAdded(TextRedactionRegion(pageNumber: page, searchText: text)),
          );
    }
    context.read<RedactBloc>().add(RedactSearchTextChanged(text));
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search for text to redact across all pages',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(
                    labelText: 'Text to redact',
                    hintText: 'e.g. John Doe',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _addTextRegion(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addTextRegion,
                child: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Text is permanently burned out — not just hidden. This cannot be undone after saving.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionRedactPanel extends StatefulWidget {
  const _RegionRedactPanel({required this.state});
  final RedactState state;

  @override
  State<_RegionRedactPanel> createState() => _RegionRedactPanelState();
}

class _RegionRedactPanelState extends State<_RegionRedactPanel> {
  Offset? _start;
  Offset? _end;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.state.currentPage;
  }

  void _onPageChanged(int page) {
    setState(() => _page = page);
    context.read<RedactBloc>().add(RedactPageChanged(page));
  }

  void _confirmRegion(Size size) {
    if (_start == null || _end == null) return;
    final left = (_start!.dx / size.width).clamp(0.0, 1.0);
    final top = (_start!.dy / size.height).clamp(0.0, 1.0);
    final right = (_end!.dx / size.width).clamp(0.0, 1.0);
    final bottom = (_end!.dy / size.height).clamp(0.0, 1.0);

    context.read<RedactBloc>().add(
          RedactRegionAdded(RectRedactionRegion(
            pageNumber: _page,
            left: left < right ? left : right,
            top: top < bottom ? top : bottom,
            right: left < right ? right : left,
            bottom: top < bottom ? bottom : top,
          )),
        );
    setState(() {
      _start = null;
      _end = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final regions = widget.state.regions;
    final pageRectRegions = regions
        .whereType<RectRedactionRegion>()
        .where((r) => r.pageNumber == _page)
        .toList();
    final pageTextRegions = regions
        .whereType<TextRedactionRegion>()
        .where((r) => r.pageNumber == _page)
        .toList();
    final totalOnPage = pageRectRegions.length + pageTextRegions.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text('Page:', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _page > 1 ? () => _onPageChanged(_page - 1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$_page / ${widget.state.document.pageCount}'),
                    if (totalOnPage > 0)
                      Text(
                        '$totalOnPage region${totalOnPage == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: _page < widget.state.document.pageCount
                    ? () => _onPageChanged(_page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
              const Spacer(),
              // Mini page strip showing which pages have regions
              if (regions.isNotEmpty) _PageDotStrip(
                pageCount: widget.state.document.pageCount,
                currentPage: _page,
                pagesWithRegions: regions.map((r) => r.pageNumber).toSet(),
                onTap: _onPageChanged,
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onPanStart: (d) => setState(() => _start = d.localPosition),
                onPanUpdate: (d) => setState(() => _end = d.localPosition),
                onPanEnd: (_) => _confirmRegion(size),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PdfPagePreview(
                      filePath: widget.state.document.file.path,
                      pageNumber: _page,
                    ),

                    // Committed rect regions for this page
                    ...pageRectRegions.map(
                      (r) => Positioned(
                        left: r.left * size.width,
                        top: r.top * size.height,
                        child: Container(
                          width: (r.right - r.left) * size.width,
                          height: (r.bottom - r.top) * size.height,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.78),
                            border: Border.all(
                              color: const Color(0xFFDC2626),
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.lock_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Live drag rectangle
                    if (_start != null && _end != null)
                      Positioned(
                        left: [_start!.dx, _end!.dx].reduce((a, b) => a < b ? a : b),
                        top: [_start!.dy, _end!.dy].reduce((a, b) => a < b ? a : b),
                        child: Container(
                          width: (_start!.dx - _end!.dx).abs(),
                          height: (_start!.dy - _end!.dy).abs(),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                            border: Border.all(
                              color: const Color(0xFFDC2626),
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                    // Text redaction count chip
                    if (pageTextRegions.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.text_fields_rounded,
                                  color: Colors.white, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                '${pageTextRegions.length} text redaction${pageTextRegions.length == 1 ? '' : 's'}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Hint label at bottom
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Drag to mark area for redaction',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PageDotStrip extends StatelessWidget {
  const _PageDotStrip({
    required this.pageCount,
    required this.currentPage,
    required this.pagesWithRegions,
    required this.onTap,
  });

  final int pageCount;
  final int currentPage;
  final Set<int> pagesWithRegions;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    // Only show up to 10 dots; beyond that just show a count
    if (pageCount > 10) {
      final count = pagesWithRegions.length;
      return Text(
        '$count page${count == 1 ? '' : 's'} marked',
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFFDC2626),
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(pageCount, (i) {
        final page = i + 1;
        final hasRegion = pagesWithRegions.contains(page);
        final isCurrent = page == currentPage;
        return GestureDetector(
          onTap: () => onTap(page),
          child: Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasRegion
                  ? const Color(0xFFDC2626)
                  : Theme.of(context).colorScheme.outlineVariant,
              border: isCurrent
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

class _PdfPagePreview extends StatefulWidget {
  const _PdfPagePreview({required this.filePath, required this.pageNumber});
  final String filePath;
  final int pageNumber;

  @override
  State<_PdfPagePreview> createState() => _PdfPagePreviewState();
}

class _PdfPagePreviewState extends State<_PdfPagePreview> {
  Uint8List? _bytes;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _renderPage();
  }

  @override
  void didUpdateWidget(_PdfPagePreview old) {
    super.didUpdateWidget(old);
    if (old.pageNumber != widget.pageNumber || old.filePath != widget.filePath) {
      _renderPage();
    }
  }

  Future<void> _renderPage() async {
    setState(() {
      _loading = true;
      _error = null;
      _bytes = null;
    });
    try {
      final doc = await pdfx.PdfDocument.openFile(widget.filePath);
      final page = await doc.getPage(widget.pageNumber);
      final rendered = await page.render(
        width: page.width * 2,
        height: page.height * 2,
        format: pdfx.PdfPageImageFormat.png,
      );
      await page.close();
      await doc.close();
      if (mounted) {
        setState(() {
          _bytes = rendered?.bytes;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (_loading) {
      return Container(
        color: colorScheme.surfaceContainerHighest,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _bytes == null) {
      return Container(
        color: colorScheme.surfaceContainerHighest,
        child: Center(
          child: Text(
            'Could not render page',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return Container(
      color: Colors.white,
      child: Image.memory(_bytes!, fit: BoxFit.contain),
    );
  }
}

class _RegionList extends StatelessWidget {
  const _RegionList({required this.regions});
  final List<RedactionRegion> regions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxHeight: 180),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              '${regions.length} redaction${regions.length == 1 ? '' : 's'} queued',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: regions.length,
              itemBuilder: (context, index) {
                final region = regions[index];
                final label = switch (region) {
                  TextRedactionRegion(searchText: final t) =>
                    'Text: "$t" — page ${region.pageNumber}',
                  RectRedactionRegion() => 'Region on page ${region.pageNumber}',
                };
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.block_rounded, size: 18),
                  title: Text(label, style: const TextStyle(fontSize: 13)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () =>
                        context.read<RedactBloc>().add(RedactRegionRemoved(index)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
