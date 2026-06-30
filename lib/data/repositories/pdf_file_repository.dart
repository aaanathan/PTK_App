import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

class PdfFileRepository implements PdfRepository {
  PdfFileRepository({required PdfEngine engine}) : _engine = engine;

  final PdfEngine _engine;

  @override
  Future<PdfOperationResult<PdfDocument>> pickAndOpen() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.isEmpty) {
      return const PdfOperationFailure('No file selected');
    }

    final path = result.files.single.path;
    if (path == null) {
      return const PdfOperationFailure('Could not access selected file path');
    }

    return openFromFile(File(path));
  }

  @override
  Future<PdfOperationResult<PdfDocument>> openFromFile(File file) async {
    if (!await file.exists()) {
      return PdfOperationFailure('File not found: ${file.path}');
    }

    final extension = p.extension(file.path).toLowerCase();
    if (extension != '.pdf') {
      return PdfOperationFailure('Not a PDF file: ${file.path}');
    }

    return _engine.open(file);
  }

  @override
  Future<PdfOperationResult<File>> saveToDownloads(
    File sourceFile,
    String suggestedName,
  ) async {
    try {
      final dir = await _resolveOutputDirectory();
      final dest = File(p.join(dir.path, suggestedName));
      final resolved = await _resolveCollision(dest);
      await sourceFile.copy(resolved.path);
      return PdfOperationSuccess(resolved);
    } catch (e) {
      return PdfOperationFailure('Failed to save file', cause: e);
    }
  }

  @override
  Future<List<PdfDocument>> getRecentDocuments() async {
    return const [];
  }

  @override
  Future<void> addToRecent(PdfDocument document) async {
    // No-op: we do not keep any trace of files in the app.
  }

  @override
  Future<void> removeFromRecent(String documentId) async {
    // No-op
  }

  @override
  Future<void> cleanupTempFiles({Duration maxAge = const Duration(hours: 24)}) async {
    final tempDir = await getTempDirectory();
    if (!await tempDir.exists()) return;

    final cutoff = DateTime.now().subtract(maxAge);
    await for (final entity in tempDir.list()) {
      if (entity is File) {
        final modified = await entity.lastModified();
        if (modified.isBefore(cutoff)) {
          await entity.delete();
        }
      }
    }
  }

  @override
  Future<Directory> getTempDirectory() async {
    final base = await getTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'ptk_temp'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<bool> hasAvailableSpace(int requiredBytes) async {
    // On mobile, we use a heuristic: attempt to stat the temp directory's
    // volume. If the stat fails, assume space is available.
    try {
      final dir = await getTemporaryDirectory();
      final stat = await FileStat.stat(dir.path);
      // FileStat doesn't expose free space; return true as a safe default.
      // A real implementation should use platform channels or `df` on POSIX.
      return stat.type != FileSystemEntityType.notFound;
    } catch (_) {
      return true;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<Directory> _resolveOutputDirectory() async {
    if (Platform.isAndroid) {
      // Use the app's external files directory which is user-visible.
      final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
      if (dirs != null && dirs.isNotEmpty) return dirs.first;
    }
    // iOS: use the app's Documents directory (accessible via Files app).
    return getApplicationDocumentsDirectory();
  }

  Future<File> _resolveCollision(File file) async {
    if (!await file.exists()) return file;

    final dir = file.parent.path;
    final base = p.basenameWithoutExtension(file.path);
    final ext = p.extension(file.path);
    var counter = 1;

    File candidate;
    do {
      candidate = File(p.join(dir, '${base}_$counter$ext'));
      counter++;
    } while (await candidate.exists());

    return candidate;
  }
}
