import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_speed_event.dart';
part 'video_speed_state.dart';

class VideoSpeedBloc extends Bloc<VideoSpeedEvent, VideoSpeedState> {
  VideoSpeedBloc() : super(const VideoSpeedState()) {
    on<VideoSpeedFilePicked>(_onFilePicked);
    on<VideoSpeedChanged>(_onSpeedChanged);
    on<VideoSpeedExecute>(_onExecute);
    on<VideoSpeedReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoSpeedFilePicked event,
    Emitter<VideoSpeedState> emit,
  ) async {
    emit(state.copyWith(status: VideoSpeedStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoSpeedStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoSpeedStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onSpeedChanged(VideoSpeedChanged event, Emitter<VideoSpeedState> emit) {
    emit(state.copyWith(speed: event.speed.clamp(0.5, 2.0)));
  }

  Future<void> _onExecute(
    VideoSpeedExecute event,
    Emitter<VideoSpeedState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoSpeedStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'speed_$suffix$ext');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final speed = state.speed.toStringAsFixed(4);
      final videoSpeed = (1.0 / state.speed).toStringAsFixed(4);
      // setpts adjusts video frame timing; atempo adjusts audio pitch-neutrally
      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -filter_complex "[0:v]setpts=${videoSpeed}*PTS[v];[0:a]atempo=$speed[a]" -map "[v]" -map "[a]" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg speed change failed');
      }

      emit(state.copyWith(
        status: VideoSpeedStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoSpeedStatus.failure,
        errorMessage: 'Speed change failed: $e',
      ));
    }
  }

  void _onReset(VideoSpeedReset event, Emitter<VideoSpeedState> emit) {
    emit(const VideoSpeedState());
  }
}
