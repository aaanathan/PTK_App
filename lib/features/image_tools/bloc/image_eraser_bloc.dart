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

part 'image_eraser_event.dart';
part 'image_eraser_state.dart';

class ImageEraserBloc extends Bloc<ImageEraserEvent, ImageEraserState> {
  ImageEraserBloc() : super(const ImageEraserState()) {
    on<ImageEraserFilePicked>(_onFilePicked);
    on<ImageEraserToleranceChanged>(_onToleranceChanged);
    on<ImageEraserColorPresetChanged>(_onPresetChanged);
    on<ImageEraserEyeDropperToggled>(_onEyeDropperToggled);
    on<ImageEraserSampleColorAt>(_onSampleColorAt);
    on<ImageEraserExecute>(_onExecute);
    on<ImageEraserPreviewExecute>(_onPreviewExecute);
    on<ImageEraserReset>(_onReset);
  }

  img.Image? _decodedImage;

  Future<void> _onFilePicked(
    ImageEraserFilePicked event,
    Emitter<ImageEraserState> emit,
  ) async {
    emit(state.copyWith(status: ImageEraserStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tiff', 'tif', 'ico'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageEraserStatus.idle));
      return;
    }

    final file = File(result.files.first.path!);
    final bytes = await file.readAsBytes();

    try {
      final (decoded, info) = await Isolate.run(() {
        final image = img.decodeImage(Uint8List.fromList(bytes));
        if (image == null) throw Exception('Unsupported image format');
        
        final corners = [
          image.getPixel(0, 0),
          image.getPixel(image.width - 1, 0),
          image.getPixel(0, image.height - 1),
          image.getPixel(image.width - 1, image.height - 1),
        ];

        int sumR = 0, sumG = 0, sumB = 0;
        for (final p in corners) {
          sumR += p.r.toInt();
          sumG += p.g.toInt();
          sumB += p.b.toInt();
        }

        final avgColor = [
          (sumR / corners.length).round(),
          (sumG / corners.length).round(),
          (sumB / corners.length).round(),
        ];
        return (image, (image.width, image.height, avgColor));
      });

      _decodedImage = decoded;

      emit(state.copyWith(
        status: ImageEraserStatus.idle,
        inputFile: file,
        originalWidth: info.$1,
        originalHeight: info.$2,
        detectedColor: info.$3,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageEraserStatus.failure,
        errorMessage: 'Could not read image: $e',
      ));
    }
  }

  void _onToleranceChanged(
    ImageEraserToleranceChanged event,
    Emitter<ImageEraserState> emit,
  ) {
    emit(state.copyWith(tolerance: event.tolerance.clamp(0.0, 100.0)));
  }

  void _onPresetChanged(
    ImageEraserColorPresetChanged event,
    Emitter<ImageEraserState> emit,
  ) {
    emit(state.copyWith(
      preset: event.preset,
      detectedColor: event.customColor ?? state.detectedColor,
      isEyeDropperActive: false, // Turn off eye dropper when switching presets
    ));
  }

  void _onEyeDropperToggled(
    ImageEraserEyeDropperToggled event,
    Emitter<ImageEraserState> emit,
  ) {
    emit(state.copyWith(
      isEyeDropperActive: event.isActive,
      preset: event.isActive ? 'custom' : state.preset,
    ));
  }

  void _onSampleColorAt(
    ImageEraserSampleColorAt event,
    Emitter<ImageEraserState> emit,
  ) {
    if (_decodedImage == null) return;
    final wImg = _decodedImage!.width;
    final hImg = _decodedImage!.height;

    final s = math.min(event.boxWidth / wImg, event.boxHeight / hImg);
    final wRender = wImg * s;
    final hRender = hImg * s;

    final xOffset = (event.boxWidth - wRender) / 2;
    final yOffset = (event.boxHeight - hRender) / 2;

    final rx = event.localX - xOffset;
    final ry = event.localY - yOffset;

    if (rx >= 0 && rx < wRender && ry >= 0 && ry < hRender) {
      final px = ((rx / wRender) * wImg).floor().clamp(0, wImg - 1);
      final py = ((ry / hRender) * hImg).floor().clamp(0, hImg - 1);

      final pixel = _decodedImage!.getPixel(px, py);
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();

      emit(state.copyWith(
        preset: 'custom',
        detectedColor: [r, g, b],
      ));
    }
  }

  Future<void> _onExecute(
    ImageEraserExecute event,
    Emitter<ImageEraserState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageEraserStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_no_bg_${const Uuid().v4().substring(0, 8)}.png',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final target = state.targetColor;
      final tolerance = state.tolerance;
      final outputBytes = await Isolate.run(() => _eraseBackground(
            inputBytes,
            target[0],
            target[1],
            target[2],
            tolerance,
          ));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageEraserStatus.success,
        outputFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageEraserStatus.failure,
        errorMessage: 'Background erasure failed: $e',
      ));
    }
  }

  Future<void> _onPreviewExecute(
    ImageEraserPreviewExecute event,
    Emitter<ImageEraserState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageEraserStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_preview_no_bg_${const Uuid().v4().substring(0, 8)}.png',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final target = state.targetColor;
      final tolerance = state.tolerance;
      final outputBytes = await Isolate.run(() => _eraseBackground(
            inputBytes,
            target[0],
            target[1],
            target[2],
            tolerance,
          ));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageEraserStatus.previewSuccess,
        previewFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageEraserStatus.failure,
        errorMessage: 'Preview generation failed: $e',
      ));
    }
  }

  void _onReset(ImageEraserReset event, Emitter<ImageEraserState> emit) {
    _decodedImage = null;
    emit(const ImageEraserState());
  }
}

List<int> _eraseBackground(
  List<int> inputBytes,
  int targetR,
  int targetG,
  int targetB,
  double tolerance,
) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');

  final rgbaImage = image.numChannels == 4 ? image : image.convert(numChannels: 4);
  const maxDist = 441.67;
  final threshold = (tolerance / 100.0) * maxDist;

  for (final frame in rgbaImage.frames) {
    for (final pixel in frame) {
      final r = pixel.r;
      final g = pixel.g;
      final b = pixel.b;

      final dist = math.sqrt(
        (r - targetR) * (r - targetR) +
        (g - targetG) * (g - targetG) +
        (b - targetB) * (b - targetB)
      );

      if (dist <= threshold) {
        pixel.a = 0;
      }
    }
  }

  return img.encodePng(rgbaImage, level: 9);
}
