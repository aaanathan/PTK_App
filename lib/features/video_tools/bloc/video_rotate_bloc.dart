import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_rotate_event.dart';
part 'video_rotate_state.dart';

class VideoRotateBloc extends Bloc<VideoRotateEvent, VideoRotateState> {
  VideoRotateBloc() : super(const VideoRotateState()) {
    on<VideoRotateFilePicked>(_onFilePicked);
    on<VideoRotateTransformChanged>(_onTransformChanged);
    on<VideoRotateExecute>(_onExecute);
    on<VideoRotateReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoRotateFilePicked event,
    Emitter<VideoRotateState> emit,
  ) async {
    emit(state.copyWith(status: VideoRotateStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoRotateStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoRotateStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onTransformChanged(
    VideoRotateTransformChanged event,
    Emitter<VideoRotateState> emit,
  ) {
    emit(state.copyWith(transform: event.transform));
  }

  Future<void> _onExecute(
    VideoRotateExecute event,
    Emitter<VideoRotateState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoRotateStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'rotate_$suffix.mp4');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final input = state.inputFile!.path;
      final filter = state.transform.ffmpegFilter;

      final session = await FFmpegKit.execute(
        '-i "$input" -vf "$filter" -c:a copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg failed: $output');
      }

      emit(state.copyWith(
        status: VideoRotateStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoRotateStatus.failure,
        errorMessage: 'Transform failed: $e',
      ));
    }
  }

  void _onReset(VideoRotateReset event, Emitter<VideoRotateState> emit) {
    emit(const VideoRotateState());
  }
}
