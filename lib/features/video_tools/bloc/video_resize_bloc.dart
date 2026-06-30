import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_resize_event.dart';
part 'video_resize_state.dart';

class VideoResizeBloc extends Bloc<VideoResizeEvent, VideoResizeState> {
  VideoResizeBloc() : super(const VideoResizeState()) {
    on<VideoResizeFilePicked>(_onFilePicked);
    on<VideoResizePresetChanged>(_onPresetChanged);
    on<VideoResizeExecute>(_onExecute);
    on<VideoResizeReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoResizeFilePicked event,
    Emitter<VideoResizeState> emit,
  ) async {
    emit(state.copyWith(status: VideoResizeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoResizeStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoResizeStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onPresetChanged(
    VideoResizePresetChanged event,
    Emitter<VideoResizeState> emit,
  ) {
    emit(state.copyWith(preset: event.preset));
  }

  Future<void> _onExecute(
    VideoResizeExecute event,
    Emitter<VideoResizeState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoResizeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'resize_$suffix.mp4');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final input = state.inputFile!.path;
      final parts = state.preset.split('x');
      final w = parts[0];
      final h = parts[1];

      final session = await FFmpegKit.execute(
        '-i "$input" -vf "scale=$w:$h" -c:a copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg failed: $output');
      }

      emit(state.copyWith(
        status: VideoResizeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoResizeStatus.failure,
        errorMessage: 'Resize failed: $e',
      ));
    }
  }

  void _onReset(VideoResizeReset event, Emitter<VideoResizeState> emit) {
    emit(const VideoResizeState());
  }
}
