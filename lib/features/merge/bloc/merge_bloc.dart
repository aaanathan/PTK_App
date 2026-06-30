import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

part 'merge_event.dart';
part 'merge_state.dart';

class MergeBloc extends Bloc<MergeEvent, MergeState> {
  MergeBloc({
    required PdfRepository repository,
    required PdfEngine engine,
    PdfDocument? initialDocument,
  })  : _repository = repository,
        _engine = engine,
        super(MergeState(
          documents: initialDocument != null ? [initialDocument] : [],
        )) {
    on<MergeAddDocuments>(_onAddDocuments);
    on<MergeRemoveDocument>(_onRemoveDocument);
    on<MergeReorderDocuments>(_onReorder);
    on<MergeExecute>(_onExecute);
    on<MergeReset>(_onReset);
  }

  final PdfRepository _repository;
  final PdfEngine _engine;

  Future<void> _onAddDocuments(MergeAddDocuments event, Emitter<MergeState> emit) async {
    emit(state.copyWith(status: MergeStatus.loading));

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );

    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: MergeStatus.idle));
      return;
    }

    final newDocs = <PdfDocument>[];
    for (final f in result.files) {
      if (f.path == null) continue;
      final openResult = await _repository.openFromFile(File(f.path!));
      if (openResult is PdfOperationSuccess<PdfDocument>) {
        newDocs.add(openResult.value);
      }
    }

    emit(state.copyWith(
      status: MergeStatus.idle,
      documents: [...state.documents, ...newDocs],
    ));
  }

  void _onRemoveDocument(MergeRemoveDocument event, Emitter<MergeState> emit) {
    final updated = List<PdfDocument>.from(state.documents)..removeAt(event.index);
    emit(state.copyWith(documents: updated));
  }

  void _onReorder(MergeReorderDocuments event, Emitter<MergeState> emit) {
    final list = List<PdfDocument>.from(state.documents);
    final item = list.removeAt(event.oldIndex);
    list.insert(event.newIndex, item);
    emit(state.copyWith(documents: list));
  }

  Future<void> _onExecute(MergeExecute event, Emitter<MergeState> emit) async {
    if (state.documents.length < 2) {
      emit(state.copyWith(
        status: MergeStatus.failure,
        errorMessage: 'Select at least 2 PDFs to merge.',
      ));
      return;
    }

    emit(state.copyWith(status: MergeStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(state.documents.first.file.path);
    final outputPath = p.join(tempDir.path, '${baseName}_merged.pdf');

    final result = await _engine.merge(state.documents, outputPath);

    switch (result) {
      case PdfOperationSuccess(value: final file):
        emit(state.copyWith(status: MergeStatus.success, outputFile: file));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: MergeStatus.failure, errorMessage: msg));
    }
  }

  void _onReset(MergeReset event, Emitter<MergeState> emit) {
    emit(const MergeState());
  }
}
