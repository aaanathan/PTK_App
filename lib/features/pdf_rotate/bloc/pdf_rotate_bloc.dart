import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';

part 'pdf_rotate_event.dart';
part 'pdf_rotate_state.dart';

class PdfRotateBloc extends Bloc<PdfRotateEvent, PdfRotateState> {
  PdfRotateBloc() : super(const PdfRotateState()) {
    on<PdfRotateFilePicked>(_onFilePicked);
    on<PdfRotateAngleChanged>(_onAngleChanged);
    on<PdfRotatePageToggled>(_onPageToggled);
    on<PdfRotateSelectAll>(_onSelectAll);
    on<PdfRotateExecute>(_onExecute);
    on<PdfRotateReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfRotateFilePicked event,
    Emitter<PdfRotateState> emit,
  ) async {
    emit(state.copyWith(status: PdfRotateStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfRotateStatus.idle));
      return;
    }
    final file = File(result.files.first.path!);
    final bytes = await file.readAsBytes();
    final count = await Isolate.run(() => _pageCount(bytes));
    emit(state.copyWith(
      status: PdfRotateStatus.idle,
      inputFile: file,
      pageCount: count,
      selectedPages: Set.from(List.generate(count, (i) => i)),
    ));
  }

  void _onAngleChanged(PdfRotateAngleChanged event, Emitter<PdfRotateState> emit) {
    emit(state.copyWith(rotationAngle: event.angle));
  }

  void _onPageToggled(PdfRotatePageToggled event, Emitter<PdfRotateState> emit) {
    final pages = Set<int>.from(state.selectedPages);
    if (pages.contains(event.pageIndex)) {
      pages.remove(event.pageIndex);
    } else {
      pages.add(event.pageIndex);
    }
    emit(state.copyWith(selectedPages: pages));
  }

  void _onSelectAll(PdfRotateSelectAll event, Emitter<PdfRotateState> emit) {
    final allSelected = state.selectedPages.length == state.pageCount;
    final pages = allSelected ? <int>{} : Set<int>.from(List.generate(state.pageCount, (i) => i));
    emit(state.copyWith(selectedPages: pages));
  }

  Future<void> _onExecute(PdfRotateExecute event, Emitter<PdfRotateState> emit) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: PdfRotateStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path, 'ptk_pdf',
        '${baseName}_rotated_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final angle = state.rotationAngle;
      final pages = state.selectedPages;
      final outputBytes = await Isolate.run(() => _rotatePdf(inputBytes, pages, angle));
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: PdfRotateStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(status: PdfRotateStatus.failure, errorMessage: 'Rotation failed: $e'));
    }
  }

  void _onReset(PdfRotateReset event, Emitter<PdfRotateState> emit) {
    emit(const PdfRotateState());
  }
}

int _pageCount(List<int> bytes) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes));
  final count = doc.pages.count;
  doc.dispose();
  return count;
}

List<int> _rotatePdf(List<int> bytes, Set<int> pages, int angle) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes));
  final pdfAngle = switch (angle) {
    90 => PdfPageRotateAngle.rotateAngle90,
    180 => PdfPageRotateAngle.rotateAngle180,
    270 => PdfPageRotateAngle.rotateAngle270,
    _ => PdfPageRotateAngle.rotateAngle0,
  };
  for (var i = 0; i < doc.pages.count; i++) {
    if (pages.contains(i)) {
      doc.pages[i].rotation = pdfAngle;
    }
  }
  final result = doc.saveSync();
  doc.dispose();
  return result;
}
