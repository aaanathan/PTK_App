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

part 'image_filter_event.dart';
part 'image_filter_state.dart';

class ImageFilterBloc extends Bloc<ImageFilterEvent, ImageFilterState> {
  ImageFilterBloc() : super(const ImageFilterState()) {
    on<ImageFilterFilePicked>(_onFilePicked);
    on<ImageFilterTypeChanged>(_onTypeChanged);
    on<ImageFilterBrightnessChanged>(_onBrightnessChanged);
    on<ImageFilterContrastChanged>(_onContrastChanged);
    on<ImageFilterExecute>(_onExecute);
    on<ImageFilterReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageFilterFilePicked event,
    Emitter<ImageFilterState> emit,
  ) async {
    emit(state.copyWith(status: ImageFilterStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageFilterStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: ImageFilterStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onTypeChanged(ImageFilterTypeChanged event, Emitter<ImageFilterState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onBrightnessChanged(
      ImageFilterBrightnessChanged event, Emitter<ImageFilterState> emit) {
    emit(state.copyWith(brightness: event.value));
  }

  void _onContrastChanged(
      ImageFilterContrastChanged event, Emitter<ImageFilterState> emit) {
    emit(state.copyWith(contrast: event.value));
  }

  Future<void> _onExecute(
    ImageFilterExecute event,
    Emitter<ImageFilterState> emit,
  ) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: ImageFilterStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final filterName = state.filter.name;
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_${filterName}_${const Uuid().v4().substring(0, 8)}.jpg',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final filterNameStr = filterName;
      final brightness = state.brightness;
      final contrast = state.contrast;
      final outputBytes = await Isolate.run(
        () => _applyFilter(inputBytes, filterNameStr, brightness, contrast),
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: ImageFilterStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: ImageFilterStatus.failure,
        errorMessage: 'Filter failed: $e',
      ));
    }
  }

  void _onReset(ImageFilterReset event, Emitter<ImageFilterState> emit) {
    emit(const ImageFilterState());
  }
}

List<int> _applyFilter(
    List<int> bytes, String filterName, double brightness, double contrast) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Failed to decode image');
  img.Image result = image;
  switch (filterName) {
    case 'grayscale':
      result = img.grayscale(image);
    case 'sepia':
      result = img.sepia(image);
    case 'brightness':
      result = img.adjustColor(image, brightness: brightness.clamp(-1.0, 1.0));
    case 'contrast':
      result = img.adjustColor(image, contrast: contrast.clamp(-1.0, 1.0));
    case 'invert':
      result = img.invert(image);
    case 'emboss':
      result = img.emboss(image);
    case 'sobel':
      result = img.sobel(image);
    case 'blur':
      result = img.gaussianBlur(image, radius: 5);
    case 'pixelate':
      result = img.pixelate(image, size: 5);
    case 'vignette':
      result = img.vignette(image);
    case 'monochrome':
      result = img.monochrome(image);
  }
  return img.encodeJpg(result, quality: 85);
}
