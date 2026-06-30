// ignore_for_file: avoid_redundant_argument_values
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/compression_level.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart' as domain;
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/entities/redaction_region.dart';
import 'package:ptk_app/core/domain/entities/split_config.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:uuid/uuid.dart';

class SyncfusionPdfEngine implements PdfEngine {
  static const _uuid = Uuid();

  @override
  Future<PdfOperationResult<domain.PdfDocument>> open(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final sfDoc = sf.PdfDocument(inputBytes: bytes);
      final pageCount = sfDoc.pages.count;
      sfDoc.dispose();

      final doc = domain.PdfDocument(
        id: _uuid.v4(),
        file: file,
        name: p.basenameWithoutExtension(file.path),
        pageCount: pageCount,
        fileSizeBytes: await file.length(),
        createdAt: DateTime.now(),
      );
      return PdfOperationSuccess(doc);
    } catch (e) {
      return PdfOperationFailure('Failed to open PDF: ${file.path}', cause: e);
    }
  }

  @override
  Future<SingleFileResult> merge(
    List<domain.PdfDocument> documents,
    String outputPath, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final result = await Isolate.run(
        () => _mergeIsolate(documents.map((d) => d.file.path).toList(), outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Merge failed', cause: e);
    }
  }

  @override
  Future<MultiFileResult> split(
    domain.PdfDocument document,
    SplitConfig config,
    String outputDirectory,
  ) async {
    try {
      final paths = await Isolate.run(
        () => _splitIsolate(document.file.path, document.name, config, outputDirectory),
      );
      return PdfOperationSuccess(paths.map(File.new).toList());
    } catch (e) {
      return PdfOperationFailure('Split failed', cause: e);
    }
  }

  @override
  Future<SingleFileResult> redact(
    domain.PdfDocument document,
    List<RedactionRegion> regions,
    String outputPath,
  ) async {
    try {
      final result = await Isolate.run(
        () => _redactIsolate(document.file.path, regions, outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Redaction failed', cause: e);
    }
  }

  @override
  Future<SingleFileResult> compress(
    domain.PdfDocument document,
    CompressionLevel level,
    String outputPath,
  ) async {
    try {
      final result = await Isolate.run(
        () => _compressIsolate(document.file.path, level, outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Compression failed', cause: e);
    }
  }

  @override
  Future<SingleFileResult> reorder(
    domain.PdfDocument document,
    List<int> newPageOrder,
    String outputPath,
  ) async {
    try {
      final result = await Isolate.run(
        () => _reorderIsolate(document.file.path, newPageOrder, outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Reorder failed', cause: e);
    }
  }

  @override
  Future<SingleFileResult> deletePages(
    domain.PdfDocument document,
    List<int> pageNumbers,
    String outputPath,
  ) async {
    try {
      final keepOrder = List.generate(document.pageCount, (i) => i + 1)
          .where((page) => !pageNumbers.contains(page))
          .toList();
      final result = await Isolate.run(
        () => _reorderIsolate(document.file.path, keepOrder, outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Delete pages failed', cause: e);
    }
  }

  @override
  Future<SingleFileResult> rotatePages(
    domain.PdfDocument document,
    List<int> pageNumbers,
    int degrees,
    String outputPath,
  ) async {
    try {
      final result = await Isolate.run(
        () => _rotatePagesIsolate(document.file.path, pageNumbers, degrees, outputPath),
      );
      return PdfOperationSuccess(File(result));
    } catch (e) {
      return PdfOperationFailure('Rotate pages failed', cause: e);
    }
  }

  @override
  Future<PdfOperationResult<Uint8List>> renderPage(
    domain.PdfDocument document,
    int pageNumber,
    double scale,
  ) async {
    // Delegated to the pdfx package in the presentation layer.
    return const PdfOperationFailure(
      'renderPage is handled by pdfx in the presentation layer',
    );
  }

  @override
  void dispose() {}
}

// ---------------------------------------------------------------------------
// Isolate-safe top-level functions — no closures, no Flutter bindings.
// ---------------------------------------------------------------------------

String _mergeIsolate(List<String> inputPaths, String outputPath) {
  final out = sf.PdfDocument();

  for (final path in inputPaths) {
    final bytes = File(path).readAsBytesSync();
    final src = sf.PdfDocument(inputBytes: bytes);
    final total = src.pages.count;

    for (var i = 0; i < total; i++) {
      final template = src.pages[i].createTemplate();
      out.pageSettings.size = src.pages[i].size;
      final destPage = out.pages.add();
      destPage.graphics.drawPdfTemplate(template, Offset.zero);
    }
    src.dispose();
  }

  final saved = out.saveSync();
  out.dispose();
  File(outputPath).writeAsBytesSync(saved);
  return outputPath;
}

List<String> _splitIsolate(
  String inputPath,
  String baseName,
  SplitConfig config,
  String outputDir,
) {
  final bytes = File(inputPath).readAsBytesSync();
  final src = sf.PdfDocument(inputBytes: bytes);
  final totalPages = src.pages.count;
  final outputPaths = <String>[];

  List<List<int>> groups;

  switch (config) {
    case SplitByPageRanges(ranges: final ranges):
      groups = ranges
          .map((r) => List.generate(r.$2 - r.$1 + 1, (i) => r.$1 - 1 + i))
          .toList();

    case SplitEveryNPages(n: final n):
      groups = [];
      for (var start = 0; start < totalPages; start += n) {
        final end = (start + n).clamp(0, totalPages);
        groups.add(List.generate(end - start, (i) => start + i));
      }

    case SplitExtractPages(pageNumbers: final pages):
      groups = pages.map((pg) => [pg - 1]).toList();
  }

  for (var i = 0; i < groups.length; i++) {
    final pageIndices = groups[i];
    final out = sf.PdfDocument();

    for (final pageIndex in pageIndices) {
      if (pageIndex >= 0 && pageIndex < totalPages) {
        final template = src.pages[pageIndex].createTemplate();
        out.pageSettings.size = src.pages[pageIndex].size;
        final destPage = out.pages.add();
        destPage.graphics.drawPdfTemplate(template, Offset.zero);
      }
    }

    final saved = out.saveSync();
    out.dispose();

    final outPath = p.join(outputDir, '${baseName}_part${i + 1}.pdf');
    File(outPath).writeAsBytesSync(saved);
    outputPaths.add(outPath);
  }

  src.dispose();
  return outputPaths;
}

String _redactIsolate(
  String inputPath,
  List<RedactionRegion> regions,
  String outputPath,
) {
  final bytes = File(inputPath).readAsBytesSync();
  final doc = sf.PdfDocument(inputBytes: bytes);

  for (final region in regions) {
    final pageIndex = region.pageNumber - 1;
    if (pageIndex < 0 || pageIndex >= doc.pages.count) continue;
    final page = doc.pages[pageIndex];
    final pageSize = page.size;

    switch (region) {
      case TextRedactionRegion(searchText: final searchText):
        final extractor = sf.PdfTextExtractor(doc);
        final textLines = extractor.extractTextLines(
          startPageIndex: pageIndex,
          endPageIndex: pageIndex,
        );
        for (final line in textLines) {
          if (line.text.contains(searchText)) {
            page.graphics.drawRectangle(
              bounds: line.bounds,
              brush: sf.PdfSolidBrush(sf.PdfColor(0, 0, 0)),
            );
          }
        }

      case RectRedactionRegion(:final left, :final top, :final right, :final bottom):
        final bounds = Rect.fromLTRB(
          left * pageSize.width,
          top * pageSize.height,
          right * pageSize.width,
          bottom * pageSize.height,
        );
        page.graphics.drawRectangle(
          bounds: bounds,
          brush: sf.PdfSolidBrush(sf.PdfColor(0, 0, 0)),
        );
    }
  }

  final saved = doc.saveSync();
  doc.dispose();
  File(outputPath).writeAsBytesSync(saved);
  return outputPath;
}

String _compressIsolate(String inputPath, CompressionLevel level, String outputPath) {
  final bytes = File(inputPath).readAsBytesSync();
  final doc = sf.PdfDocument(inputBytes: bytes);

  doc.compressionLevel = switch (level) {
    CompressionLevel.high => sf.PdfCompressionLevel.normal,
    CompressionLevel.balanced => sf.PdfCompressionLevel.best,
    CompressionLevel.small => sf.PdfCompressionLevel.best,
  };

  final saved = doc.saveSync();
  doc.dispose();
  File(outputPath).writeAsBytesSync(saved);
  return outputPath;
}

String _reorderIsolate(String inputPath, List<int> newPageOrder, String outputPath) {
  final bytes = File(inputPath).readAsBytesSync();
  final src = sf.PdfDocument(inputBytes: bytes);
  final totalPages = src.pages.count;
  final out = sf.PdfDocument();

  for (final pageNum in newPageOrder) {
    final pageIndex = pageNum - 1;
    if (pageIndex < 0 || pageIndex >= totalPages) continue;
    final template = src.pages[pageIndex].createTemplate();
    out.pageSettings.size = src.pages[pageIndex].size;
    final destPage = out.pages.add();
    destPage.graphics.drawPdfTemplate(template, Offset.zero);
  }

  final saved = out.saveSync();
  src.dispose();
  out.dispose();
  File(outputPath).writeAsBytesSync(saved);
  return outputPath;
}

String _rotatePagesIsolate(
  String inputPath,
  List<int> pageNumbers,
  int degrees,
  String outputPath,
) {
  final bytes = File(inputPath).readAsBytesSync();
  final doc = sf.PdfDocument(inputBytes: bytes);

  final rotation = switch (degrees % 360) {
    90 => sf.PdfPageRotateAngle.rotateAngle90,
    180 => sf.PdfPageRotateAngle.rotateAngle180,
    270 => sf.PdfPageRotateAngle.rotateAngle270,
    _ => sf.PdfPageRotateAngle.rotateAngle0,
  };

  for (final pageNum in pageNumbers) {
    final index = pageNum - 1;
    if (index >= 0 && index < doc.pages.count) {
      doc.pages[index].rotation = rotation;
    }
  }

  final saved = doc.saveSync();
  doc.dispose();
  File(outputPath).writeAsBytesSync(saved);
  return outputPath;
}
