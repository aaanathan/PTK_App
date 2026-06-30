import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';

class PageThumbnailGrid extends StatefulWidget {
  const PageThumbnailGrid({
    required this.document,
    super.key,
    this.selectedPages,
    this.onSelectionChanged,
    this.multiSelect = true,
  });

  final PdfDocument document;
  final Set<int>? selectedPages;
  final ValueChanged<Set<int>>? onSelectionChanged;
  final bool multiSelect;

  @override
  State<PageThumbnailGrid> createState() => _PageThumbnailGridState();
}

class _PageThumbnailGridState extends State<PageThumbnailGrid> {
  final Map<int, Uint8List> _thumbnails = {};
  late Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(widget.selectedPages ?? {});
    _loadThumbnails();
  }

  Future<void> _loadThumbnails() async {
    final doc = await pdfx.PdfDocument.openFile(widget.document.file.path);
    for (var i = 1; i <= doc.pagesCount; i++) {
      if (!mounted) break;
      final page = await doc.getPage(i);
      final image = await page.render(
        width: page.width * 0.5,
        height: page.height * 0.5,
        format: pdfx.PdfPageImageFormat.png,
      );
      await page.close();
      if (!mounted) break;
      setState(() {
        _thumbnails[i] = image!.bytes;
      });
    }
    await doc.close();
  }

  void _toggle(int pageNum) {
    setState(() {
      if (widget.multiSelect) {
        if (_selected.contains(pageNum)) {
          _selected.remove(pageNum);
        } else {
          _selected.add(pageNum);
        }
      } else {
        _selected = {pageNum};
      }
    });
    widget.onSelectionChanged?.call(Set.from(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pageCount = widget.document.pageCount;

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: pageCount,
      itemBuilder: (context, index) {
        final pageNum = index + 1;
        final isSelected = _selected.contains(pageNum);
        final thumbnail = _thumbnails[pageNum];

        return GestureDetector(
          onTap: () => _toggle(pageNum),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (thumbnail != null)
                    Image.memory(thumbnail, fit: BoxFit.cover)
                  else
                    Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        'Page $pageNum',
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: colorScheme.primary,
                        child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
