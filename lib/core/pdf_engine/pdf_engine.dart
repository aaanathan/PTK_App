import 'dart:io';
import 'dart:typed_data';

import 'package:ptk_app/core/domain/entities/compression_level.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/entities/redaction_region.dart';
import 'package:ptk_app/core/domain/entities/split_config.dart';

abstract class PdfEngine {
  Future<PdfOperationResult<PdfDocument>> open(File file);

  Future<SingleFileResult> merge(
    List<PdfDocument> documents,
    String outputPath, {
    void Function(double progress)? onProgress,
  });

  Future<MultiFileResult> split(
    PdfDocument document,
    SplitConfig config,
    String outputDirectory,
  );

  Future<SingleFileResult> redact(
    PdfDocument document,
    List<RedactionRegion> regions,
    String outputPath,
  );

  Future<SingleFileResult> compress(
    PdfDocument document,
    CompressionLevel level,
    String outputPath,
  );

  Future<SingleFileResult> reorder(
    PdfDocument document,
    List<int> newPageOrder,
    String outputPath,
  );

  Future<SingleFileResult> deletePages(
    PdfDocument document,
    List<int> pageNumbers,
    String outputPath,
  );

  Future<SingleFileResult> rotatePages(
    PdfDocument document,
    List<int> pageNumbers,
    int degrees,
    String outputPath,
  );

  Future<PdfOperationResult<Uint8List>> renderPage(
    PdfDocument document,
    int pageNumber,
    double scale,
  );

  void dispose();
}
