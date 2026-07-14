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

part 'image_watermark_event.dart';
part 'image_watermark_state.dart';

class ImageWatermarkBloc extends Bloc<ImageWatermarkEvent, ImageWatermarkState> {
  ImageWatermarkBloc() : super(const ImageWatermarkState()) {
    on<ImageWatermarkFilePicked>(_onFilePicked);
    on<ImageWatermarkTextChanged>(_onTextChanged);
    on<ImageWatermarkOpacityChanged>(_onOpacityChanged);
    on<ImageWatermarkPositionChanged>(_onPositionChanged);
    on<ImageWatermarkExecute>(_onExecute);
    on<ImageWatermarkReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageWatermarkFilePicked event,
    Emitter<ImageWatermarkState> emit,
  ) async {
    emit(state.copyWith(status: ImageWatermarkStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'bmp', 'gif', 'webp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageWatermarkStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: ImageWatermarkStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onTextChanged(
    ImageWatermarkTextChanged event,
    Emitter<ImageWatermarkState> emit,
  ) {
    emit(state.copyWith(watermarkText: event.text));
  }

  void _onOpacityChanged(
    ImageWatermarkOpacityChanged event,
    Emitter<ImageWatermarkState> emit,
  ) {
    emit(state.copyWith(opacity: event.opacity.clamp(0.1, 1.0)));
  }

  void _onPositionChanged(
    ImageWatermarkPositionChanged event,
    Emitter<ImageWatermarkState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  Future<void> _onExecute(
    ImageWatermarkExecute event,
    Emitter<ImageWatermarkState> emit,
  ) async {
    if (!state.isReady) return;
    emit(state.copyWith(status: ImageWatermarkStatus.processing));

    try {
      final inputBytes = await state.inputFile!.readAsBytes();
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final ext = p.extension(state.inputFile!.path).toLowerCase();
      final outExt = (ext == '.png' || ext == '.gif' || ext == '.bmp') ? ext : '.jpg';
      final outPath = p.join(tempDir.path, 'ptk_img', 'watermark_$suffix$outExt');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final params = _WatermarkParams(
        inputBytes: inputBytes,
        text: state.watermarkText,
        opacity: state.opacity,
        position: state.position,
        outPath: outPath,
      );

      await Isolate.run(() => _applyWatermark(params));

      emit(state.copyWith(
        status: ImageWatermarkStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageWatermarkStatus.failure,
        errorMessage: 'Watermark failed: $e',
      ));
    }
  }

  void _onReset(ImageWatermarkReset event, Emitter<ImageWatermarkState> emit) {
    emit(const ImageWatermarkState());
  }
}

class _WatermarkParams {
  const _WatermarkParams({
    required this.inputBytes,
    required this.text,
    required this.opacity,
    required this.position,
    required this.outPath,
  });

  final Uint8List inputBytes;
  final String text;
  final double opacity;
  final WatermarkPosition position;
  final String outPath;
}

void _applyWatermark(_WatermarkParams params) {
  final image = img.decodeImage(params.inputBytes);
  if (image == null) throw Exception('Could not decode image');

  final alpha = (params.opacity * 255).round().clamp(0, 255);
  final color = img.ColorRgba8(255, 255, 255, alpha);

  const fontSize = 32;
  final font = img.arial24;
  final text = params.text;

  // Estimate text width as ~fontSize * 0.6 per character
  final textW = (text.length * fontSize * 0.6).round();
  final textH = fontSize + 8;

  int x;
  int y;
  switch (params.position) {
    case WatermarkPosition.topLeft:
      x = 12; y = 12;
    case WatermarkPosition.topRight:
      x = image.width - textW - 12; y = 12;
    case WatermarkPosition.center:
      x = (image.width - textW) ~/ 2; y = (image.height - textH) ~/ 2;
    case WatermarkPosition.bottomLeft:
      x = 12; y = image.height - textH - 12;
    case WatermarkPosition.bottomRight:
      x = image.width - textW - 12; y = image.height - textH - 12;
  }

  img.drawString(image, text, font: font, x: x, y: y, color: color);

  final ext = p.extension(params.outPath).toLowerCase();
  final Uint8List outBytes;
  if (ext == '.png') {
    outBytes = img.encodePng(image, level: 9);
  } else if (ext == '.gif') {
    outBytes = img.encodeGif(image);
  } else if (ext == '.bmp') {
    outBytes = img.encodeBmp(image);
  } else {
    outBytes = img.encodeJpg(image, quality: 85);
  }
  File(params.outPath).writeAsBytesSync(outBytes);
}
