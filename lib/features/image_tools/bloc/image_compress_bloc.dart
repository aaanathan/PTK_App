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

part 'image_compress_event.dart';
part 'image_compress_state.dart';

class ImageCompressBloc extends Bloc<ImageCompressEvent, ImageCompressState> {
  ImageCompressBloc() : super(const ImageCompressState()) {
    on<ImageCompressFilePicked>(_onFilePicked);
    on<ImageCompressQualityChanged>(_onQualityChanged);
    on<ImageCompressExecute>(_onExecute);
    on<ImageCompressPreviewExecute>(_onPreviewExecute);
    on<ImageCompressReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageCompressFilePicked event,
    Emitter<ImageCompressState> emit,
  ) async {
    emit(state.copyWith(status: ImageCompressStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageCompressStatus.idle));
      return;
    }

    final file = File(result.files.first.path!);
    final sizeBytes = await file.length();
    emit(state.copyWith(
      status: ImageCompressStatus.idle,
      inputFile: file,
      inputSizeBytes: sizeBytes,
    ));
  }

  void _onQualityChanged(
    ImageCompressQualityChanged event,
    Emitter<ImageCompressState> emit,
  ) {
    emit(state.copyWith(quality: event.quality.clamp(1, 100)));
  }

  Future<void> _onExecute(
    ImageCompressExecute event,
    Emitter<ImageCompressState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageCompressStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_q${state.quality}_${const Uuid().v4().substring(0, 8)}.jpg',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final quality = state.quality;
      final outputBytes = await Isolate.run(() => _compressImage(inputBytes, quality));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageCompressStatus.success,
        outputFile: outFile,
        outputSizeBytes: outputBytes.length,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageCompressStatus.failure,
        errorMessage: 'Compression failed: $e',
      ));
    }
  }

  Future<void> _onPreviewExecute(
    ImageCompressPreviewExecute event,
    Emitter<ImageCompressState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageCompressStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_preview_q${state.quality}_${const Uuid().v4().substring(0, 8)}.jpg',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final quality = state.quality;
      final outputBytes = await Isolate.run(() => _compressImage(inputBytes, quality));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageCompressStatus.previewSuccess,
        previewFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageCompressStatus.failure,
        errorMessage: 'Preview generation failed: $e',
      ));
    }
  }

  void _onReset(ImageCompressReset event, Emitter<ImageCompressState> emit) {
    emit(const ImageCompressState());
  }
}

List<int> _compressImage(List<int> inputBytes, int quality) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');
  return img.encodeJpg(image, quality: quality);
}
