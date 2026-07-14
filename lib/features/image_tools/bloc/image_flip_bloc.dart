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

part 'image_flip_event.dart';
part 'image_flip_state.dart';

class ImageFlipBloc extends Bloc<ImageFlipEvent, ImageFlipState> {
  ImageFlipBloc() : super(const ImageFlipState()) {
    on<ImageFlipFilePicked>(_onFilePicked);
    on<ImageFlipDirectionChanged>(_onDirectionChanged);
    on<ImageFlipExecute>(_onExecute);
    on<ImageFlipReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageFlipFilePicked event,
    Emitter<ImageFlipState> emit,
  ) async {
    emit(state.copyWith(status: ImageFlipStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageFlipStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: ImageFlipStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onDirectionChanged(ImageFlipDirectionChanged event, Emitter<ImageFlipState> emit) {
    emit(state.copyWith(direction: event.direction));
  }

  Future<void> _onExecute(
    ImageFlipExecute event,
    Emitter<ImageFlipState> emit,
  ) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: ImageFlipStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = p.extension(state.inputFile!.path).toLowerCase().replaceFirst('.', '');
      final outExt = (ext == 'png') ? 'png' : 'jpg';
      final dirLabel = state.direction == FlipDirection.horizontal ? 'h' : 'v';
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_flip${dirLabel}_${const Uuid().v4().substring(0, 8)}.$outExt',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final isHorizontal = state.direction == FlipDirection.horizontal;
      final isPng = outExt == 'png';
      final outputBytes = await Isolate.run(() => _flipImage(inputBytes, isHorizontal, isPng));

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: ImageFlipStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: ImageFlipStatus.failure,
        errorMessage: 'Flip failed: $e',
      ));
    }
  }

  void _onReset(ImageFlipReset event, Emitter<ImageFlipState> emit) {
    emit(const ImageFlipState());
  }
}

List<int> _flipImage(List<int> bytes, bool isHorizontal, bool isPng) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Failed to decode image');
  final flipped = isHorizontal ? img.flipHorizontal(image) : img.flipVertical(image);
  return isPng ? img.encodePng(flipped, level: 9) : img.encodeJpg(flipped, quality: 85);
}
