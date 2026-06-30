import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_trim_event.dart';
part 'video_trim_state.dart';

class VideoTrimBloc extends Bloc<VideoTrimEvent, VideoTrimState> {
  VideoTrimBloc() : super(const VideoTrimState()) {
    on<VideoTrimFilePicked>(_onFilePicked);
    on<VideoTrimStartChanged>(_onStartChanged);
    on<VideoTrimEndChanged>(_onEndChanged);
    on<VideoTrimExecute>(_onExecute);
    on<VideoTrimReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoTrimFilePicked event,
    Emitter<VideoTrimState> emit,
  ) async {
    emit(state.copyWith(status: VideoTrimStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoTrimStatus.idle));
      return;
    }
    final file = File(result.files.first.path!);
    emit(state.copyWith(
      status: VideoTrimStatus.idle,
      inputFile: file,
      startSeconds: 0.0,
      endSeconds: 30.0,
    ));
  }

  void _onStartChanged(
    VideoTrimStartChanged event,
    Emitter<VideoTrimState> emit,
  ) {
    emit(state.copyWith(startSeconds: event.seconds));
  }

  void _onEndChanged(
    VideoTrimEndChanged event,
    Emitter<VideoTrimState> emit,
  ) {
    emit(state.copyWith(endSeconds: event.seconds));
  }

  Future<void> _onExecute(
    VideoTrimExecute event,
    Emitter<VideoTrimState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoTrimStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'trim_$suffix.mp4');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final input = state.inputFile!.path;
      final start = state.startSeconds;
      final end = state.endSeconds;

      final session = await FFmpegKit.execute(
        '-i "$input" -ss $start -to $end -c copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg failed: $output');
      }

      emit(state.copyWith(
        status: VideoTrimStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoTrimStatus.failure,
        errorMessage: 'Trim failed: $e',
      ));
    }
  }

  void _onReset(VideoTrimReset event, Emitter<VideoTrimState> emit) {
    emit(const VideoTrimState());
  }
}
