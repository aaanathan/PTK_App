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

part 'pdf_watermark_event.dart';
part 'pdf_watermark_state.dart';

class PdfWatermarkBloc extends Bloc<PdfWatermarkEvent, PdfWatermarkState> {
  PdfWatermarkBloc() : super(const PdfWatermarkState()) {
    on<PdfWatermarkFilePicked>(_onFilePicked);
    on<PdfWatermarkTextChanged>(_onTextChanged);
    on<PdfWatermarkOpacityChanged>(_onOpacityChanged);
    on<PdfWatermarkFontSizeChanged>(_onFontSizeChanged);
    on<PdfWatermarkExecute>(_onExecute);
    on<PdfWatermarkReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfWatermarkFilePicked event,
    Emitter<PdfWatermarkState> emit,
  ) async {
    emit(state.copyWith(status: PdfWatermarkStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfWatermarkStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: PdfWatermarkStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onTextChanged(PdfWatermarkTextChanged event, Emitter<PdfWatermarkState> emit) {
    emit(state.copyWith(watermarkText: event.text));
  }

  void _onOpacityChanged(PdfWatermarkOpacityChanged event, Emitter<PdfWatermarkState> emit) {
    emit(state.copyWith(opacity: event.opacity));
  }

  void _onFontSizeChanged(PdfWatermarkFontSizeChanged event, Emitter<PdfWatermarkState> emit) {
    emit(state.copyWith(fontSize: event.fontSize));
  }

  Future<void> _onExecute(PdfWatermarkExecute event, Emitter<PdfWatermarkState> emit) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: PdfWatermarkStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path, 'ptk_pdf',
        '${baseName}_watermarked_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final text = state.watermarkText;
      final opacity = state.opacity;
      final fontSize = state.fontSize;
      final outputBytes = await Isolate.run(
        () => _addWatermark(inputBytes, text, opacity, fontSize),
      );
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: PdfWatermarkStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(status: PdfWatermarkStatus.failure, errorMessage: 'Failed: $e'));
    }
  }

  void _onReset(PdfWatermarkReset event, Emitter<PdfWatermarkState> emit) {
    emit(const PdfWatermarkState());
  }
}

List<int> _addWatermark(List<int> bytes, String text, double opacity, double fontSize) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes));
  final font = PdfStandardFont(PdfFontFamily.helvetica, fontSize, style: PdfFontStyle.bold);
  final brush = PdfSolidBrush(PdfColor(180, 180, 180));
  final textSize = font.measureString(text);

  for (var i = 0; i < doc.pages.count; i++) {
    final page = doc.pages[i];
    final size = page.getClientSize();
    final graphics = page.graphics;

    graphics.save();
    graphics.setTransparency(opacity);
    graphics.translateTransform(size.width / 2, size.height / 2);
    graphics.rotateTransform(-45);
    graphics.drawString(
      text, font,
      brush: brush,
      bounds: Rect.fromLTWH(-textSize.width / 2, -textSize.height / 2, textSize.width, textSize.height),
    );
    graphics.restore();
  }

  final result = doc.saveSync();
  doc.dispose();
  return result;
}
