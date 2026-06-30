import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/compression_level.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

part 'compress_event.dart';
part 'compress_state.dart';

class CompressBloc extends Bloc<CompressEvent, CompressState> {
  CompressBloc({
    required PdfDocument document,
    required PdfRepository repository,
    required PdfEngine engine,
  })  : _document = document,
        _repository = repository,
        _engine = engine,
        super(CompressState(document: document)) {
    on<CompressLevelChanged>(_onLevelChanged);
    on<CompressExecute>(_onExecute);
    on<CompressPreviewExecute>(_onPreviewExecute);
    on<CompressReset>(_onReset);
  }

  final PdfDocument _document;
  final PdfRepository _repository;
  final PdfEngine _engine;

  void _onLevelChanged(CompressLevelChanged event, Emitter<CompressState> emit) {
    emit(state.copyWith(level: event.level));
  }

  Future<void> _onExecute(CompressExecute event, Emitter<CompressState> emit) async {
    emit(state.copyWith(status: CompressStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(_document.file.path);
    final outputPath = p.join(tempDir.path, '${baseName}_compressed.pdf');

    final result = await _engine.compress(_document, state.level, outputPath);

    switch (result) {
      case PdfOperationSuccess(value: final file):
        emit(state.copyWith(
          status: CompressStatus.success,
          outputFile: file,
          outputSizeBytes: file.lengthSync(),
        ));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: CompressStatus.failure, errorMessage: msg));
    }
  }

  Future<void> _onPreviewExecute(
    CompressPreviewExecute event,
    Emitter<CompressState> emit,
  ) async {
    emit(state.copyWith(status: CompressStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(_document.file.path);
    final outputPath = p.join(tempDir.path, '${baseName}_preview.pdf');

    final result = await _engine.compress(_document, state.level, outputPath);

    switch (result) {
      case PdfOperationSuccess(value: final file):
        emit(state.copyWith(
          status: CompressStatus.previewSuccess,
          previewFile: file,
        ));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: CompressStatus.failure, errorMessage: msg));
    }
  }

  void _onReset(CompressReset event, Emitter<CompressState> emit) {
    emit(CompressState(document: _document));
  }
}
