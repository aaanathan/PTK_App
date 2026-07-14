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

part 'image_rotate_event.dart';
part 'image_rotate_state.dart';

class ImageRotateBloc extends Bloc<ImageRotateEvent, ImageRotateState> {
  ImageRotateBloc() : super(const ImageRotateState()) {
    on<ImageRotateFilePicked>(_onFilePicked);
    on<ImageRotateAngleChanged>(_onAngleChanged);
    on<ImageRotateExecute>(_onExecute);
    on<ImageRotateReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageRotateFilePicked event,
    Emitter<ImageRotateState> emit,
  ) async {
    emit(state.copyWith(status: ImageRotateStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageRotateStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: ImageRotateStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onAngleChanged(ImageRotateAngleChanged event, Emitter<ImageRotateState> emit) {
    emit(state.copyWith(angle: event.angle));
  }

  Future<void> _onExecute(
    ImageRotateExecute event,
    Emitter<ImageRotateState> emit,
  ) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: ImageRotateStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).toLowerCase().replaceFirst('.', '');
      final outExt = (ext == 'png') ? 'png' : 'jpg';
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_rot${state.angle}_${const Uuid().v4().substring(0, 8)}.$outExt',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final angle = state.angle;
      final isPng = outExt == 'png';
      final outputBytes = await Isolate.run(() => _rotateImage(inputBytes, angle, isPng));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: ImageRotateStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: ImageRotateStatus.failure,
        errorMessage: 'Rotation failed: $e',
      ));
    }
  }

  void _onReset(ImageRotateReset event, Emitter<ImageRotateState> emit) {
    emit(const ImageRotateState());
  }
}

List<int> _rotateImage(List<int> bytes, int angle, bool isPng) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Failed to decode image');
  final rotated = img.copyRotate(image, angle: angle.toDouble());
  return isPng ? img.encodePng(rotated, level: 9) : img.encodeJpg(rotated, quality: 85);
}
