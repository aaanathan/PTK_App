import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'image_crop_event.dart';
part 'image_crop_state.dart';

class ImageCropBloc extends Bloc<ImageCropEvent, ImageCropState> {
  ImageCropBloc() : super(const ImageCropState()) {
    on<ImageCropFilePicked>(_onFilePicked);
    on<ImageCropExecute>(_onExecute);
    on<ImageCropPreviewExecute>(_onPreviewExecute);
    on<ImageCropReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageCropFilePicked event,
    Emitter<ImageCropState> emit,
  ) async {
    emit(state.copyWith(status: ImageCropStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tiff', 'tif', 'ico'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageCropStatus.idle));
      return;
    }

    final file = File(result.files.first.path!);
    final bytes = await file.readAsBytes();

    try {
      final (w, h) = await Isolate.run(() => _readDimensions(bytes));
      emit(state.copyWith(
        status: ImageCropStatus.idle,
        inputFile: file,
        originalWidth: w,
        originalHeight: h,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageCropStatus.failure,
        errorMessage: 'Could not read image: $e',
      ));
    }
  }

  Future<void> _onExecute(
    ImageCropExecute event,
    Emitter<ImageCropState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageCropStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).replaceFirst('.', '').toLowerCase();
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_cropped_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final outputBytes = await Isolate.run(() => _cropImage(
            inputBytes,
            event.x,
            event.y,
            event.width,
            event.height,
            ext,
          ));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageCropStatus.success,
        outputFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageCropStatus.failure,
        errorMessage: 'Crop failed: $e',
      ));
    }
  }

  Future<void> _onPreviewExecute(
    ImageCropPreviewExecute event,
    Emitter<ImageCropState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageCropStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).replaceFirst('.', '').toLowerCase();
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_preview_cropped_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final outputBytes = await Isolate.run(() => _cropImage(
            inputBytes,
            event.x,
            event.y,
            event.width,
            event.height,
            ext,
          ));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageCropStatus.previewSuccess,
        previewFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageCropStatus.failure,
        errorMessage: 'Preview generation failed: $e',
      ));
    }
  }

  void _onReset(ImageCropReset event, Emitter<ImageCropState> emit) {
    emit(const ImageCropState());
  }
}

(int, int) _readDimensions(List<int> bytes) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Unsupported image format');
  return (image.width, image.height);
}

List<int> _cropImage(
  List<int> inputBytes,
  int x,
  int y,
  int width,
  int height,
  String ext,
) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');
  final cropped = img.copyCrop(
    image,
    x: x,
    y: y,
    width: width,
    height: height,
  );
  return switch (ext) {
    'png' => img.encodePng(cropped, level: 9),
    'webp' => img.encodeJpg(cropped, quality: 85),
    'bmp' => img.encodeBmp(cropped),
    'gif' => img.encodeGif(cropped),
    'tiff' || 'tif' => img.encodeTiff(cropped),
    'ico' => img.encodeIco(cropped),
    _ => img.encodeJpg(cropped, quality: 85),
  };
}
