import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/entities/redaction_region.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

part 'redact_event.dart';
part 'redact_state.dart';

class RedactBloc extends Bloc<RedactEvent, RedactState> {
  RedactBloc({
    required PdfDocument document,
    required PdfRepository repository,
    required PdfEngine engine,
  })  : _document = document,
        _repository = repository,
        _engine = engine,
        super(RedactState(document: document)) {
    on<RedactModeChanged>(_onModeChanged);
    on<RedactSearchTextChanged>(_onSearchTextChanged);
    on<RedactRegionAdded>(_onRegionAdded);
    on<RedactRegionRemoved>(_onRegionRemoved);
    on<RedactPageChanged>(_onPageChanged);
    on<RedactExecute>(_onExecute);
    on<RedactReset>(_onReset);
  }

  final PdfDocument _document;
  final PdfRepository _repository;
  final PdfEngine _engine;

  void _onModeChanged(RedactModeChanged event, Emitter<RedactState> emit) {
    emit(state.copyWith(mode: event.mode));
  }

  void _onSearchTextChanged(RedactSearchTextChanged event, Emitter<RedactState> emit) {
    emit(state.copyWith(searchText: event.text));
  }

  void _onRegionAdded(RedactRegionAdded event, Emitter<RedactState> emit) {
    final updated = [...state.regions, event.region];
    emit(state.copyWith(regions: updated));
  }

  void _onRegionRemoved(RedactRegionRemoved event, Emitter<RedactState> emit) {
    final updated = List<RedactionRegion>.from(state.regions)..removeAt(event.index);
    emit(state.copyWith(regions: updated));
  }

  void _onPageChanged(RedactPageChanged event, Emitter<RedactState> emit) {
    emit(state.copyWith(currentPage: event.pageNumber));
  }

  Future<void> _onExecute(RedactExecute event, Emitter<RedactState> emit) async {
    if (state.regions.isEmpty) {
      emit(state.copyWith(
        status: RedactStatus.failure,
        errorMessage: 'Add at least one redaction region before applying.',
      ));
      return;
    }

    emit(state.copyWith(status: RedactStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(_document.file.path);
    final outputPath = p.join(tempDir.path, '${baseName}_redacted.pdf');

    final result = await _engine.redact(_document, state.regions, outputPath);

    switch (result) {
      case PdfOperationSuccess(value: final file):
        emit(state.copyWith(status: RedactStatus.success, outputFile: file));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: RedactStatus.failure, errorMessage: msg));
    }
  }

  void _onReset(RedactReset event, Emitter<RedactState> emit) {
    emit(RedactState(document: _document));
  }
}
