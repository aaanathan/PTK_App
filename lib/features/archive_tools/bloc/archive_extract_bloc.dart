import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'archive_extract_event.dart';
part 'archive_extract_state.dart';

class ArchiveExtractBloc extends Bloc<ArchiveExtractEvent, ArchiveExtractState> {
  ArchiveExtractBloc() : super(const ArchiveExtractState()) {
    on<ArchiveExtractFilePicked>(_onFilePicked);
    on<ArchiveExtractExecute>(_onExecute);
    on<ArchiveExtractReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ArchiveExtractFilePicked event,
    Emitter<ArchiveExtractState> emit,
  ) async {
    emit(state.copyWith(status: ArchiveExtractStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'tar', 'gz', 'bz2', 'tgz'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ArchiveExtractStatus.idle));
      return;
    }
    final file = File(result.files.first.path!);
    final bytes = await file.readAsBytes();
    final entries = await Isolate.run(() => _listContents(bytes, p.extension(file.path)));
    emit(state.copyWith(
      status: ArchiveExtractStatus.idle,
      inputFile: file,
      contents: entries,
    ));
  }

  Future<void> _onExecute(ArchiveExtractExecute event, Emitter<ArchiveExtractState> emit) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ArchiveExtractStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final outDir = Directory(
        p.join(tempDir.path, 'ptk_archive', 'extracted_${const Uuid().v4().substring(0, 8)}'),
      );
      await outDir.create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final ext = p.extension(state.inputFile!.path).toLowerCase();
      final extractedFiles = await Isolate.run(() => _extract(inputBytes, ext, outDir.path));
      emit(state.copyWith(
        status: ArchiveExtractStatus.success,
        outputFiles: extractedFiles.map(File.new).toList(),
        outputDirectory: outDir.path,
      ));
    } catch (e) {
      emit(state.copyWith(status: ArchiveExtractStatus.failure, errorMessage: 'Extraction failed: $e'));
    }
  }

  void _onReset(ArchiveExtractReset event, Emitter<ArchiveExtractState> emit) {
    emit(const ArchiveExtractState());
  }
}

List<String> _listContents(List<int> bytes, String ext) {
  try {
    final archive = _decodeArchive(bytes, ext.toLowerCase());
    return archive.files.map((f) => f.name).toList();
  } catch (_) {
    return [];
  }
}

List<String> _extract(List<int> bytes, String ext, String outDir) {
  final archive = _decodeArchive(bytes, ext.toLowerCase());
  final paths = <String>[];
  for (final file in archive.files) {
    if (file.isFile) {
      final outPath = p.join(outDir, file.name);
      final outFile = File(outPath);
      outFile.parent.createSync(recursive: true);
      outFile.writeAsBytesSync(file.content as List<int>);
      paths.add(outPath);
    }
  }
  return paths;
}

Archive _decodeArchive(List<int> bytes, String ext) {
  switch (ext) {
    case '.zip':
      return ZipDecoder().decodeBytes(bytes);
    case '.gz':
    case '.tgz':
      final decompressed = GZipDecoder().decodeBytes(bytes);
      if (ext == '.tgz') return TarDecoder().decodeBytes(decompressed);
      return ZipDecoder().decodeBytes(decompressed);
    case '.bz2':
      final decompressed = BZip2Decoder().decodeBytes(bytes);
      return TarDecoder().decodeBytes(decompressed);
    case '.tar':
      return TarDecoder().decodeBytes(bytes);
    default:
      return ZipDecoder().decodeBytes(bytes);
  }
}
