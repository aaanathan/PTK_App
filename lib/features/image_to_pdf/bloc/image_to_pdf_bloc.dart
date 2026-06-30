import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';

part 'image_to_pdf_event.dart';
part 'image_to_pdf_state.dart';

class ImageToPdfBloc extends Bloc<ImageToPdfEvent, ImageToPdfState> {
  ImageToPdfBloc() : super(const ImageToPdfState()) {
    on<ImageToPdfFilesAdded>(_onFilesAdded);
    on<ImageToPdfFileRemoved>(_onFileRemoved);
    on<ImageToPdfExecute>(_onExecute);
    on<ImageToPdfReset>(_onReset);
  }

  Future<void> _onFilesAdded(
    ImageToPdfFilesAdded event,
    Emitter<ImageToPdfState> emit,
  ) async {
    emit(state.copyWith(status: ImageToPdfStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageToPdfStatus.idle));
      return;
    }
    final newFiles = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();
    final combined = [...state.inputFiles, ...newFiles];
    emit(state.copyWith(status: ImageToPdfStatus.idle, inputFiles: combined));
  }

  void _onFileRemoved(ImageToPdfFileRemoved event, Emitter<ImageToPdfState> emit) {
    final updated = List<File>.from(state.inputFiles)..removeAt(event.index);
    emit(state.copyWith(inputFiles: updated));
  }

  Future<void> _onExecute(
    ImageToPdfExecute event,
    Emitter<ImageToPdfState> emit,
  ) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: ImageToPdfStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final outPath = p.join(
        tempDir.path,
        'ptk_pdf',
        'images_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final imageBytesList = await Future.wait(
        state.inputFiles.map((f) async => (await f.readAsBytes()).toList()),
      );

      final outputBytes = await Isolate.run(
        () => _imagesToPdf(imageBytesList),
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: ImageToPdfStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: ImageToPdfStatus.failure,
        errorMessage: 'Failed to create PDF: $e',
      ));
    }
  }

  void _onReset(ImageToPdfReset event, Emitter<ImageToPdfState> emit) {
    emit(const ImageToPdfState());
  }
}

List<int> _imagesToPdf(List<List<int>> imageBytesList) {
  final doc = PdfDocument();
  for (final imageBytes in imageBytesList) {
    final pdfBitmap = PdfBitmap(Uint8List.fromList(imageBytes));
    doc.pageSettings.size = Size(pdfBitmap.width.toDouble(), pdfBitmap.height.toDouble());
    final page = doc.pages.add();
    final size = page.getClientSize();
    page.graphics.drawImage(
      pdfBitmap,
      Rect.fromLTWH(0, 0, size.width, size.height),
    );
  }
  final result = doc.saveSync();
  doc.dispose();
  return result;
}
