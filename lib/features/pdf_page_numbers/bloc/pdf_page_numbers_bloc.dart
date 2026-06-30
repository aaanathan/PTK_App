import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';

part 'pdf_page_numbers_event.dart';
part 'pdf_page_numbers_state.dart';

class PdfPageNumbersBloc extends Bloc<PdfPageNumbersEvent, PdfPageNumbersState> {
  PdfPageNumbersBloc() : super(const PdfPageNumbersState()) {
    on<PdfPageNumbersFilePicked>(_onFilePicked);
    on<PdfPageNumbersPositionChanged>(_onPositionChanged);
    on<PdfPageNumbersFontSizeChanged>(_onFontSizeChanged);
    on<PdfPageNumbersExecute>(_onExecute);
    on<PdfPageNumbersReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfPageNumbersFilePicked event,
    Emitter<PdfPageNumbersState> emit,
  ) async {
    emit(state.copyWith(status: PdfPageNumbersStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfPageNumbersStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: PdfPageNumbersStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onPositionChanged(PdfPageNumbersPositionChanged event, Emitter<PdfPageNumbersState> emit) {
    emit(state.copyWith(position: event.position));
  }

  void _onFontSizeChanged(PdfPageNumbersFontSizeChanged event, Emitter<PdfPageNumbersState> emit) {
    emit(state.copyWith(fontSize: event.fontSize));
  }

  Future<void> _onExecute(PdfPageNumbersExecute event, Emitter<PdfPageNumbersState> emit) async {
    if (!state.hasInput) return;
    emit(state.copyWith(status: PdfPageNumbersStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path, 'ptk_pdf',
        '${baseName}_numbered_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final position = state.position;
      final fontSize = state.fontSize;
      final outputBytes = await Isolate.run(() => _addPageNumbers(inputBytes, position, fontSize));
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: PdfPageNumbersStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(status: PdfPageNumbersStatus.failure, errorMessage: 'Failed: $e'));
    }
  }

  void _onReset(PdfPageNumbersReset event, Emitter<PdfPageNumbersState> emit) {
    emit(const PdfPageNumbersState());
  }
}

List<int> _addPageNumbers(List<int> bytes, PageNumberPosition position, double fontSize) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes));
  final font = PdfStandardFont(PdfFontFamily.helvetica, fontSize);
  final brush = PdfSolidBrush(PdfColor(80, 80, 80));
  final total = doc.pages.count;

  for (var i = 0; i < total; i++) {
    final page = doc.pages[i];
    final size = page.getClientSize();
    final text = 'Page ${i + 1} of $total';
    final textSize = font.measureString(text);

    final double x;
    final double y;
    switch (position) {
      case PageNumberPosition.bottomCenter:
        x = (size.width - textSize.width) / 2;
        y = size.height - 30;
      case PageNumberPosition.bottomLeft:
        x = 20;
        y = size.height - 30;
      case PageNumberPosition.bottomRight:
        x = size.width - textSize.width - 20;
        y = size.height - 30;
      case PageNumberPosition.topCenter:
        x = (size.width - textSize.width) / 2;
        y = 15;
      case PageNumberPosition.topLeft:
        x = 20;
        y = 15;
      case PageNumberPosition.topRight:
        x = size.width - textSize.width - 20;
        y = 15;
    }

    page.graphics.drawString(
      text, font,
      brush: brush,
      bounds: Rect.fromLTWH(x, y, textSize.width + 10, textSize.height + 4),
    );
  }

  final result = doc.saveSync();
  doc.dispose();
  return result;
}
