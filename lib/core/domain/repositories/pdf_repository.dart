import 'dart:io';

import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';

abstract class PdfRepository {
  /// Open a PDF from the device file system via file picker.
  Future<PdfOperationResult<PdfDocument>> pickAndOpen();

  /// Open a PDF from a known [file] path.
  Future<PdfOperationResult<PdfDocument>> openFromFile(File file);

  /// Save [sourceFile] to the user-visible Downloads / Documents directory.
  Future<PdfOperationResult<File>> saveToDownloads(File sourceFile, String suggestedName);

  /// Returns recently opened documents (persisted across sessions).
  Future<List<PdfDocument>> getRecentDocuments();

  /// Persist [document] to the recent-files list.
  Future<void> addToRecent(PdfDocument document);

  /// Remove [documentId] from the recent-files list.
  Future<void> removeFromRecent(String documentId);

  /// Delete all temp files created by the app that are older than [maxAge].
  Future<void> cleanupTempFiles({Duration maxAge = const Duration(hours: 24)});

  /// Returns the app's temp working directory (sandboxed).
  Future<Directory> getTempDirectory();

  /// Checks whether there is enough free space for [requiredBytes].
  Future<bool> hasAvailableSpace(int requiredBytes);
}
