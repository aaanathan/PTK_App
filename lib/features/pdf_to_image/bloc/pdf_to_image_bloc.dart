import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:uuid/uuid.dart';

part 'pdf_to_image_event.dart';
part 'pdf_to_image_state.dart';

class PdfToImageBloc extends Bloc<PdfToImageEvent, PdfToImageState> {
  PdfToImageBloc() : super(const PdfToImageState()) {
    on<PdfToImageFilePicked>(_onFilePicked);
    on<PdfToImageFormatChanged>(_onFormatChanged);
    on<PdfToImageDpiChanged>(_onDpiChanged);
    on<PdfToImageExecute>(_onExecute);
    on<PdfToImageReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfToImageFilePicked event,
    Emitter<PdfToImageState> emit,
  ) async {
    emit(state.copyWith(status: PdfToImageStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfToImageStatus.idle));
      return;
    }
    final file = File(result.files.first.path!);
    final document = await PdfDocument.openFile(file.path);
    final count = document.pagesCount;
    await document.close();
    emit(state.copyWith(
      status: PdfToImageStatus.idle,
      inputFile: file,
      pageCount: count,
    ));
  }

  void _onFormatChanged(PdfToImageFormatChanged event, Emitter<PdfToImageState> emit) {
    emit(state.copyWith(format: event.format));
  }

  void _onDpiChanged(PdfToImageDpiChanged event, Emitter<PdfToImageState> emit) {
    emit(state.copyWith(dpi: event.dpi));
  }

  Future<void> _onExecute(
    PdfToImageExecute event,
    Emitter<PdfToImageState> emit,
  ) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: PdfToImageStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outDir = p.join(tempDir.path, 'ptk_img');
      await Directory(outDir).create(recursive: true);

      final document = await PdfDocument.openFile(state.inputFile!.path);
      final List<File> results = [];
      final suffix = const Uuid().v4().substring(0, 8);
      final format = state.format;
      final dpi = state.dpi;

      for (var i = 1; i <= document.pagesCount; i++) {
        final page = await document.getPage(i);
        final pageImage = await page.render(
          width: page.width * dpi / 72,
          height: page.height * dpi / 72,
          format: format == 'jpg'
              ? PdfPageImageFormat.jpeg
              : PdfPageImageFormat.png,
          quality: 90,
        );
        await page.close();
        if (pageImage != null) {
          final outPath = p.join(
            outDir,
            '${baseName}_p${i}_${suffix}.$format',
          );
          final outFile = File(outPath);
          await outFile.writeAsBytes(pageImage.bytes);
          results.add(outFile);
        }
      }
      await document.close();

      emit(state.copyWith(
        status: PdfToImageStatus.success,
        outputFiles: results,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PdfToImageStatus.failure,
        errorMessage: 'Export failed: $e',
      ));
    }
  }

  void _onReset(PdfToImageReset event, Emitter<PdfToImageState> emit) {
    emit(const PdfToImageState());
  }
}
