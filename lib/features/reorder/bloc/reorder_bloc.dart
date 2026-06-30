import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

part 'reorder_event.dart';
part 'reorder_state.dart';

class ReorderBloc extends Bloc<ReorderEvent, ReorderState> {
  ReorderBloc({
    required PdfDocument document,
    required PdfRepository repository,
    required PdfEngine engine,
  })  : _document = document,
        _repository = repository,
        _engine = engine,
        super(ReorderState(
          document: document,
          pageOrder: List.generate(document.pageCount, (i) => i + 1),
        )) {
    on<ReorderPagesReordered>(_onReordered);
    on<ReorderPagesDeleted>(_onDeleted);
    on<ReorderPagesRotated>(_onRotated);
    on<ReorderExecute>(_onExecute);
    on<ReorderReset>(_onReset);
  }

  final PdfDocument _document;
  final PdfRepository _repository;
  final PdfEngine _engine;

  void _onReordered(ReorderPagesReordered event, Emitter<ReorderState> emit) {
    final list = List<int>.from(state.pageOrder);
    final item = list.removeAt(event.oldIndex);
    list.insert(event.newIndex, item);
    emit(state.copyWith(pageOrder: list));
  }

  void _onDeleted(ReorderPagesDeleted event, Emitter<ReorderState> emit) {
    if (state.pageOrder.length <= 1) return;
    final list = List<int>.from(state.pageOrder)..removeAt(event.index);
    emit(state.copyWith(pageOrder: list, pendingRotations: state.pendingRotations));
  }

  void _onRotated(ReorderPagesRotated event, Emitter<ReorderState> emit) {
    final pageNum = state.pageOrder[event.index];
    final current = state.pendingRotations[pageNum] ?? 0;
    final updated = Map<int, int>.from(state.pendingRotations)
      ..[pageNum] = (current + 90) % 360;
    emit(state.copyWith(pendingRotations: updated));
  }

  Future<void> _onExecute(ReorderExecute event, Emitter<ReorderState> emit) async {
    emit(state.copyWith(status: ReorderStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(_document.file.path);

    // Step 1: reorder / delete pages
    var workingDoc = _document;
    final reorderPath = p.join(tempDir.path, '${baseName}_reordered.pdf');
    final reorderResult = await _engine.reorder(workingDoc, state.pageOrder, reorderPath);

    switch (reorderResult) {
      case PdfOperationSuccess(value: final f):
        final openResult = await _repository.openFromFile(f);
        if (openResult case PdfOperationSuccess(value: final d)) workingDoc = d;
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: ReorderStatus.failure, errorMessage: msg));
        return;
    }

    // Step 2: apply rotations (only for pages that have a non-zero rotation)
    final rotationsNeeded = state.pendingRotations.entries
        .where((e) => e.value != 0)
        .toList();

    if (rotationsNeeded.isNotEmpty) {
      // Rebuild page-number → new-index mapping after reorder
      for (final entry in rotationsNeeded) {
        final newIdx = state.pageOrder.indexOf(entry.key) + 1;
        if (newIdx < 1) continue;
        final rotatePath = p.join(tempDir.path, '${baseName}_rot_tmp.pdf');
        final rotResult = await _engine.rotatePages(
          workingDoc,
          [newIdx],
          entry.value,
          rotatePath,
        );
        if (rotResult case PdfOperationSuccess(value: final f)) {
          final openResult = await _repository.openFromFile(f);
          if (openResult case PdfOperationSuccess(value: final d)) workingDoc = d;
        }
      }
    }

    emit(state.copyWith(status: ReorderStatus.success, outputFile: workingDoc.file));
  }

  void _onReset(ReorderReset event, Emitter<ReorderState> emit) {
    emit(ReorderState(
      document: _document,
      pageOrder: List.generate(_document.pageCount, (i) => i + 1),
    ));
  }
}
