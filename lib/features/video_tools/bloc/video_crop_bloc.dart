import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_crop_event.dart';
part 'video_crop_state.dart';

class VideoCropBloc extends Bloc<VideoCropEvent, VideoCropState> {
  VideoCropBloc() : super(const VideoCropState()) {
    on<VideoCropFilePicked>(_onFilePicked);
    on<VideoCropWidthChanged>(_onWidthChanged);
    on<VideoCropHeightChanged>(_onHeightChanged);
    on<VideoCropXChanged>(_onXChanged);
    on<VideoCropYChanged>(_onYChanged);
    on<VideoCropExecute>(_onExecute);
    on<VideoCropReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoCropFilePicked event,
    Emitter<VideoCropState> emit,
  ) async {
    emit(state.copyWith(status: VideoCropStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoCropStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoCropStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onWidthChanged(VideoCropWidthChanged event, Emitter<VideoCropState> emit) {
    emit(state.copyWith(cropWidth: event.width.clamp(1, 9999)));
  }

  void _onHeightChanged(VideoCropHeightChanged event, Emitter<VideoCropState> emit) {
    emit(state.copyWith(cropHeight: event.height.clamp(1, 9999)));
  }

  void _onXChanged(VideoCropXChanged event, Emitter<VideoCropState> emit) {
    emit(state.copyWith(cropX: event.x.clamp(0, 9999)));
  }

  void _onYChanged(VideoCropYChanged event, Emitter<VideoCropState> emit) {
    emit(state.copyWith(cropY: event.y.clamp(0, 9999)));
  }

  Future<void> _onExecute(
    VideoCropExecute event,
    Emitter<VideoCropState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoCropStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'crop_$suffix.mp4');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final input = state.inputFile!.path;
      final w = state.cropWidth;
      final h = state.cropHeight;
      final x = state.cropX;
      final y = state.cropY;

      final session = await FFmpegKit.execute(
        '-i "$input" -vf "crop=$w:$h:$x:$y" -c:a copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg failed: $output');
      }

      emit(state.copyWith(
        status: VideoCropStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoCropStatus.failure,
        errorMessage: 'Crop failed: $e',
      ));
    }
  }

  void _onReset(VideoCropReset event, Emitter<VideoCropState> emit) {
    emit(const VideoCropState());
  }
}
