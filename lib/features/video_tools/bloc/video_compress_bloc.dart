import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_compress_event.dart';
part 'video_compress_state.dart';

class VideoCompressBloc extends Bloc<VideoCompressEvent, VideoCompressState> {
  VideoCompressBloc() : super(const VideoCompressState()) {
    on<VideoCompressFilePicked>(_onFilePicked);
    on<VideoCompressQualityChanged>(_onQualityChanged);
    on<VideoCompressExecute>(_onExecute);
    on<VideoCompressReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoCompressFilePicked event,
    Emitter<VideoCompressState> emit,
  ) async {
    emit(state.copyWith(status: VideoCompressStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoCompressStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoCompressStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onQualityChanged(
    VideoCompressQualityChanged event,
    Emitter<VideoCompressState> emit,
  ) {
    emit(state.copyWith(quality: event.quality));
  }

  Future<void> _onExecute(
    VideoCompressExecute event,
    Emitter<VideoCompressState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoCompressStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'compressed_$suffix.mp4');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -vcodec libx264 -crf ${state.quality.crf} -preset fast -acodec aac "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg compression failed');
      }

      emit(state.copyWith(
        status: VideoCompressStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoCompressStatus.failure,
        errorMessage: 'Compression failed: $e',
      ));
    }
  }

  void _onReset(VideoCompressReset event, Emitter<VideoCompressState> emit) {
    emit(const VideoCompressState());
  }
}
