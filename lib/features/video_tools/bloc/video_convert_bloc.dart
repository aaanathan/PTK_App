import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_convert_event.dart';
part 'video_convert_state.dart';

class VideoConvertBloc extends Bloc<VideoConvertEvent, VideoConvertState> {
  VideoConvertBloc() : super(const VideoConvertState()) {
    on<VideoConvertFilePicked>(_onFilePicked);
    on<VideoConvertFormatChanged>(_onFormatChanged);
    on<VideoConvertExecute>(_onExecute);
    on<VideoConvertReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoConvertFilePicked event,
    Emitter<VideoConvertState> emit,
  ) async {
    emit(state.copyWith(status: VideoConvertStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoConvertStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoConvertStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onFormatChanged(
    VideoConvertFormatChanged event,
    Emitter<VideoConvertState> emit,
  ) {
    emit(state.copyWith(targetFormat: event.format));
  }

  Future<void> _onExecute(
    VideoConvertExecute event,
    Emitter<VideoConvertState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoConvertStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
          tempDir.path, 'ptk_video', '${baseName}_$suffix.${state.targetFormat}');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg conversion failed');
      }

      emit(state.copyWith(
        status: VideoConvertStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoConvertStatus.failure,
        errorMessage: 'Conversion failed: $e',
      ));
    }
  }

  void _onReset(VideoConvertReset event, Emitter<VideoConvertState> emit) {
    emit(const VideoConvertState());
  }
}
