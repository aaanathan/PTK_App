import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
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
    on<ImageResizePresetChanged>(_onPresetChanged);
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

  void _onPresetChanged(
    ImageResizePresetChanged event,
    Emitter<ImageResizeState> emit,
  ) {
    final preset = event.preset;
    int? w = state.targetWidth;
    int? h = state.targetHeight;
    bool lock = state.lockAspect;

    switch (preset) {
      case ResizePreset.custom:
        w = state.originalWidth;
        h = state.originalHeight;
        lock = true;
        break;
      case ResizePreset.indianPassport:
        w = 350;
        h = 450;
        lock = false;
        break;
      case ResizePreset.square:
        w = 1080;
        h = 1080;
        lock = true;
        break;
      case ResizePreset.circle:
        w = 1080;
        h = 1080;
        lock = true;
        break;
    }

    emit(state.copyWith(
      preset: preset,
      targetWidth: w,
      targetHeight: h,
      lockAspect: lock,
    ));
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
      final actualExt = (state.preset == ResizePreset.circle && ext != 'png' && ext != 'webp') ? 'png' : ext;
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_${state.targetWidth}x${state.targetHeight}_${const Uuid().v4().substring(0, 8)}.$actualExt',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final tw = state.targetWidth ?? state.originalWidth ?? 0;
      final th = state.targetHeight ?? state.originalHeight ?? 0;
      final preset = state.preset;
      final outputBytes = await Isolate.run(() => _resizeImage(inputBytes, tw, th, actualExt, preset));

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
      final actualExt = (state.preset == ResizePreset.circle && ext != 'png' && ext != 'webp') ? 'png' : ext;
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_preview_${state.targetWidth}x${state.targetHeight}_${const Uuid().v4().substring(0, 8)}.$actualExt',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final tw = state.targetWidth ?? state.originalWidth ?? 0;
      final th = state.targetHeight ?? state.originalHeight ?? 0;
      final preset = state.preset;
      final outputBytes = await Isolate.run(() => _resizeImage(inputBytes, tw, th, actualExt, preset));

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

List<int> _resizeImage(List<int> inputBytes, int width, int height, String ext, ResizePreset preset) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');
  
  img.Image resized;
  
  if (preset == ResizePreset.circle) {
    final side = math.min(width, height);
    
    img.Image squareImage;
    if (image.width != image.height) {
      final size = math.min(image.width, image.height);
      final x = (image.width - size) ~/ 2;
      final y = (image.height - size) ~/ 2;
      squareImage = img.copyCrop(image, x: x, y: y, width: size, height: size);
    } else {
      squareImage = image;
    }

    resized = img.copyResize(
      squareImage,
      width: side,
      height: side,
      interpolation: img.Interpolation.linear,
    );
    
    final rgbaImage = resized.numChannels == 4 ? resized : resized.convert(numChannels: 4);
    final w = rgbaImage.width;
    final h = rgbaImage.height;
    final cx = w / 2.0;
    final cy = h / 2.0;
    final r = w / 2.0;
    
    for (final frame in rgbaImage.frames) {
      for (final pixel in frame) {
        final x = pixel.x;
        final y = pixel.y;
        final dx = x - cx + 0.5;
        final dy = y - cy + 0.5;
        if (dx * dx + dy * dy > r * r) {
          pixel.a = 0;
        }
      }
    }
    resized = rgbaImage;
  } else if (preset == ResizePreset.indianPassport) {
    final targetAspect = 350.0 / 450.0;
    final imgAspect = image.width / image.height;
    
    img.Image croppedImage;
    if (imgAspect > targetAspect) {
      final targetW = (image.height * targetAspect).round();
      final x = (image.width - targetW) ~/ 2;
      croppedImage = img.copyCrop(image, x: x, y: 0, width: targetW, height: image.height);
    } else {
      final targetH = (image.width / targetAspect).round();
      final y = (image.height - targetH) ~/ 2;
      croppedImage = img.copyCrop(image, x: 0, y: y, width: image.width, height: targetH);
    }

    resized = img.copyResize(
      croppedImage,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );
  } else if (preset == ResizePreset.square) {
    img.Image croppedImage;
    if (image.width != image.height) {
      final size = math.min(image.width, image.height);
      final x = (image.width - size) ~/ 2;
      final y = (image.height - size) ~/ 2;
      croppedImage = img.copyCrop(image, x: x, y: y, width: size, height: size);
    } else {
      croppedImage = image;
    }

    resized = img.copyResize(
      croppedImage,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );
  } else {
    resized = img.copyResize(
      image,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );
  }

  return switch (ext) {
    'png' => img.encodePng(resized, level: 9),
    'webp' => img.encodeJpg(resized, quality: 85),
    'bmp' => img.encodeBmp(resized),
    _ => img.encodeJpg(resized, quality: 85),
  };
}
