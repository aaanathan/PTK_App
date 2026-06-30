import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'archive_create_event.dart';
part 'archive_create_state.dart';

class ArchiveCreateBloc extends Bloc<ArchiveCreateEvent, ArchiveCreateState> {
  ArchiveCreateBloc() : super(const ArchiveCreateState()) {
    on<ArchiveCreateFilesAdded>(_onFilesAdded);
    on<ArchiveCreateFileRemoved>(_onFileRemoved);
    on<ArchiveCreateArchiveNameChanged>(_onNameChanged);
    on<ArchiveCreateExecute>(_onExecute);
    on<ArchiveCreateReset>(_onReset);
  }

  Future<void> _onFilesAdded(
    ArchiveCreateFilesAdded event,
    Emitter<ArchiveCreateState> emit,
  ) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null || result.files.isEmpty) return;
    final newFiles = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();
    final combined = [...state.inputFiles, ...newFiles];
    emit(state.copyWith(inputFiles: combined));
  }

  void _onFileRemoved(ArchiveCreateFileRemoved event, Emitter<ArchiveCreateState> emit) {
    final files = List<File>.from(state.inputFiles);
    if (event.index < files.length) files.removeAt(event.index);
    emit(state.copyWith(inputFiles: files));
  }

  void _onNameChanged(ArchiveCreateArchiveNameChanged event, Emitter<ArchiveCreateState> emit) {
    emit(state.copyWith(archiveName: event.name));
  }

  Future<void> _onExecute(ArchiveCreateExecute event, Emitter<ArchiveCreateState> emit) async {
    if (state.inputFiles.isEmpty) return;
    emit(state.copyWith(status: ArchiveCreateStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final archiveName = state.archiveName.isEmpty
          ? 'archive_${const Uuid().v4().substring(0, 8)}'
          : state.archiveName;
      final outPath = p.join(tempDir.path, 'ptk_archive', '$archiveName.zip');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final fileEntries = <String, List<int>>{};
      for (final file in state.inputFiles) {
        fileEntries[p.basename(file.path)] = await file.readAsBytes();
      }

      final zipBytes = await Isolate.run(() => _createZip(fileEntries));
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(zipBytes));
      emit(state.copyWith(status: ArchiveCreateStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(status: ArchiveCreateStatus.failure, errorMessage: 'Failed: $e'));
    }
  }

  void _onReset(ArchiveCreateReset event, Emitter<ArchiveCreateState> emit) {
    emit(const ArchiveCreateState());
  }
}

List<int> _createZip(Map<String, List<int>> entries) {
  final archive = Archive();
  for (final entry in entries.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return ZipEncoder().encode(archive)!;
}
