import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/features/image_tools/domain/image_file.dart';
import 'package:uuid/uuid.dart';

part 'image_convert_event.dart';
part 'image_convert_state.dart';

class ImageConvertBloc extends Bloc<ImageConvertEvent, ImageConvertState> {
  ImageConvertBloc() : super(const ImageConvertState()) {
    on<ImageConvertFilePicked>(_onFilePicked);
    on<ImageConvertFormatChanged>(_onFormatChanged);
    on<ImageConvertExecute>(_onExecute);
    on<ImageConvertReset>(_onReset);
  }

  Future<void> _onFilePicked(
    ImageConvertFilePicked event,
    Emitter<ImageConvertState> emit,
  ) async {
    emit(state.copyWith(status: ImageConvertStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tiff', 'tif', 'ico'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: ImageConvertStatus.idle));
      return;
    }

    final path = result.files.first.path!;
    final file = File(path);
    final bytes = await file.readAsBytes();

    try {
      final info = await Isolate.run(() => _decodeInfo(bytes));
      emit(state.copyWith(
        status: ImageConvertStatus.idle,
        inputFile: file,
        inputWidth: info.$1,
        inputHeight: info.$2,
        inputSizeBytes: bytes.length,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageConvertStatus.failure,
        errorMessage: 'Could not read image: $e',
      ));
    }
  }

  void _onFormatChanged(
    ImageConvertFormatChanged event,
    Emitter<ImageConvertState> emit,
  ) {
    emit(state.copyWith(outputFormat: event.format));
  }

  Future<void> _onExecute(
    ImageConvertExecute event,
    Emitter<ImageConvertState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: ImageConvertStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = state.outputFormat.extension;
      final outPath = p.join(
        tempDir.path,
        'ptk_img',
        '${baseName}_converted_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.inputFile!.readAsBytes();
      final outputBytes = await Isolate.run(
        () => _convertImage(inputBytes, state.outputFormat),
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));

      emit(state.copyWith(
        status: ImageConvertStatus.success,
        outputFile: outFile,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ImageConvertStatus.failure,
        errorMessage: 'Conversion failed: $e',
      ));
    }
  }

  void _onReset(ImageConvertReset event, Emitter<ImageConvertState> emit) {
    emit(const ImageConvertState());
  }
}

// --- Isolate-safe top-level functions ---

(int, int) _decodeInfo(List<int> bytes) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) throw Exception('Unsupported image format');
  return (image.width, image.height);
}

List<int> _convertImage(List<int> inputBytes, ImageFormat format) {
  final image = img.decodeImage(Uint8List.fromList(inputBytes));
  if (image == null) throw Exception('Failed to decode image');
  return switch (format) {
    ImageFormat.jpeg => img.encodeJpg(image, quality: 85),
    ImageFormat.png => img.encodePng(image, level: 9),
    ImageFormat.webp => img.encodeJpg(image, quality: 85),
    ImageFormat.bmp => img.encodeBmp(image),
    ImageFormat.gif => img.encodeGif(image),
    ImageFormat.tiff => img.encodeTiff(image),
    ImageFormat.ico => img.encodeIco(image),
  };
}
