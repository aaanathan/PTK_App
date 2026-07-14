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

part 'image_resize_event.dart';
part 'image_resize_state.dart';

class ImageResizeBloc extends Bloc<ImageResizeEvent, ImageResizeState> {
  ImageResizeBloc() : super(const ImageResizeState()) {
    on<ImageResizeFilePicked>(_onFilePicked);
    on<ImageResizeWidthChanged>(_onWidthChanged);
    on<ImageResizeHeightChanged>(_onHeightChanged);
    on<ImageResizeLockAspectToggled>(_onLockAspectToggled);
    on<ImageResizeExecute>(_onExecute);
    on<ImageResizePreviewExecute>(_onPreviewExecute);
    on<ImageResizeReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageResizeFilePicked event,
    Emitter<ImageResizeState> emit,
  ) async {
    emit(state.copyWith(status: ImageResizeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageResizeStatus.idle));
      return;
    }

    final file = File(result.files.first.path!);
    final bytes = await file.readAsBytes();

    try {
      final (w, h) = await Isolate.run(() => _readDimensions(bytes));
      emit(state.copyWith(
        status: ImageResizeStatus.idle,
        inputFile: file,
        originalWidth: w,
        originalHeight: h,
        targetWidth: w,
        targetHeight: h,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageResizeStatus.failure,
        errorMessage: 'Could not read image: $e',
      ));
    }
  }

  void _onWidthChanged(ImageResizeWidthChanged event, Emitter<ImageResizeState> emit) {
    final w = event.width.clamp(1, 16000);
    final h = state.lockAspect ? state.targetHeightForWidth(w) : state.targetHeight;
    emit(state.copyWith(targetWidth: w, targetHeight: h));
  }

  void _onHeightChanged(ImageResizeHeightChanged event, Emitter<ImageResizeState> emit) {
    final h = event.height.clamp(1, 16000);
    final w = state.lockAspect ? state.targetWidthForHeight(h) : state.targetWidth;
    emit(state.copyWith(targetWidth: w, targetHeight: h));
  }

  void _onLockAspectToggled(
    ImageResizeLockAspectToggled event,
    Emitter<ImageResizeState> emit,
  ) {
    emit(state.copyWith(lockAspect: !state.lockAspect));
  }

  Future<void> _onExecute(
    ImageResizeExecute event,
    Emitter<ImageResizeState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageResizeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).replaceFirst('.', '').toLowerCase();
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_${state.targetWidth}x${state.targetHeight}_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final tw = state.targetWidth ?? state.originalWidth ?? 0;
      final th = state.targetHeight ?? state.originalHeight ?? 0;
      final outputBytes = await Isolate.run(() => _resizeImage(inputBytes, tw, th, ext));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageResizeStatus.success,
        outputFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageResizeStatus.failure,
        errorMessage: 'Resize failed: $e',
      ));
    }
  }

  Future<void> _onPreviewExecute(
    ImageResizePreviewExecute event,
    Emitter<ImageResizeState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageResizeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).replaceFirst('.', '').toLowerCase();
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_preview_${state.targetWidth}x${state.targetHeight}_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final tw = state.targetWidth ?? state.originalWidth ?? 0;
      final th = state.targetHeight ?? state.originalHeight ?? 0;
      final outputBytes = await Isolate.run(() => _resizeImage(inputBytes, tw, th, ext));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageResizeStatus.previewSuccess,
        previewFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageResizeStatus.failure,
        errorMessage: 'Preview generation failed: $e',
      ));
    }
  }

  void _onReset(ImageResizeReset event, Emitter<ImageResizeState> emit) {
    emit(const ImageResizeState());
  }
}

(int, int) _readDimensions(List<int> bytes) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Unsupported image format');
  return (image.width, image.height);
}

List<int> _resizeImage(List<int> inputBytes, int width, int height, String ext) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');
  final resized = img.copyResize(
    image,
    width: width,
    height: height,
    interpolation: img.Interpolation.linear,
  );
  return switch (ext) {
    'png' => img.encodePng(resized, level: 9),
    'webp' => img.encodeJpg(resized, quality: 85),
    'bmp' => img.encodeBmp(resized),
    _ => img.encodeJpg(resized, quality: 85),
  };
}
