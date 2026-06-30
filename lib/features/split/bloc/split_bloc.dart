import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/entities/split_config.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';

part 'split_event.dart';
part 'split_state.dart';

class SplitBloc extends Bloc<SplitEvent, SplitState> {
  SplitBloc({
    required PdfDocument document,
    required PdfRepository repository,
    required PdfEngine engine,
  })  : _document = document,
        _repository = repository,
        _engine = engine,
        super(SplitState(document: document)) {
    on<SplitModeChanged>(_onModeChanged);
    on<SplitRangesUpdated>(_onRangesUpdated);
    on<SplitEveryNUpdated>(_onEveryNUpdated);
    on<SplitPagesSelectionChanged>(_onPagesSelectionChanged);
    on<SplitExecute>(_onExecute);
    on<SplitReset>(_onReset);
  }

  final PdfDocument _document;
  final PdfRepository _repository;
  final PdfEngine _engine;

  void _onModeChanged(SplitModeChanged event, Emitter<SplitState> emit) {
    emit(state.copyWith(mode: event.mode));
  }

  void _onRangesUpdated(SplitRangesUpdated event, Emitter<SplitState> emit) {
    emit(state.copyWith(rangesText: event.rangesText));
  }

  void _onEveryNUpdated(SplitEveryNUpdated event, Emitter<SplitState> emit) {
    emit(state.copyWith(everyN: event.n));
  }

  void _onPagesSelectionChanged(
    SplitPagesSelectionChanged event,
    Emitter<SplitState> emit,
  ) {
    emit(state.copyWith(selectedPages: event.selectedPages));
  }

  Future<void> _onExecute(SplitExecute event, Emitter<SplitState> emit) async {
    final config = _buildConfig();
    if (config == null) {
      emit(state.copyWith(
        status: SplitStatus.failure,
        errorMessage: 'Invalid split configuration.',
      ));
      return;
    }

    emit(state.copyWith(status: SplitStatus.processing));

    final tempDir = await _repository.getTempDirectory();
    final baseName = p.basenameWithoutExtension(_document.file.path);
    final outputDir = p.join(tempDir.path, '${baseName}_split');
    await Directory(outputDir).create(recursive: true);

    final result = await _engine.split(_document, config, outputDir);

    switch (result) {
      case PdfOperationSuccess(value: final files):
        emit(state.copyWith(status: SplitStatus.success, outputFiles: files));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: SplitStatus.failure, errorMessage: msg));
    }
  }

  void _onReset(SplitReset event, Emitter<SplitState> emit) {
    emit(SplitState(document: _document));
  }

  SplitConfig? _buildConfig() {
    switch (state.mode) {
      case SplitMode.byRange:
        final ranges = _parseRanges(state.rangesText);
        if (ranges.isEmpty) return null;
        return SplitByPageRanges(ranges);

      case SplitMode.everyN:
        if (state.everyN < 1) return null;
        return SplitEveryNPages(state.everyN);

      case SplitMode.extractPages:
        if (state.selectedPages.isEmpty) return null;
        return SplitExtractPages(state.selectedPages.toList()..sort());
    }
  }

  // Parses "1-3, 4-7, 8-end" into list of (start, end) tuples (1-indexed).
  List<(int, int)> _parseRanges(String text) {
    final total = _document.pageCount;
    final ranges = <(int, int)>[];
    for (final part in text.split(',')) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.contains('-')) {
        final halves = trimmed.split('-');
        if (halves.length != 2) continue;
        final start = int.tryParse(halves[0].trim()) ?? 0;
        final endStr = halves[1].trim().toLowerCase();
        final end = endStr == 'end' ? total : (int.tryParse(endStr) ?? 0);
        if (start >= 1 && end >= start && end <= total) {
          ranges.add((start, end));
        }
      } else {
        final page = int.tryParse(trimmed) ?? 0;
        if (page >= 1 && page <= total) ranges.add((page, page));
      }
    }
    return ranges;
  }
}
