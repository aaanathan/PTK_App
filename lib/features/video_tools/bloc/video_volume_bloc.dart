import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_volume_event.dart';
part 'video_volume_state.dart';

class VideoVolumeBloc extends Bloc<VideoVolumeEvent, VideoVolumeState> {
  VideoVolumeBloc() : super(const VideoVolumeState()) {
    on<VideoVolumeFilePicked>(_onFilePicked);
    on<VideoVolumeChanged>(_onVolumeChanged);
    on<VideoVolumeMuteToggled>(_onMuteToggled);
    on<VideoVolumeExecute>(_onExecute);
    on<VideoVolumeReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoVolumeFilePicked event,
    Emitter<VideoVolumeState> emit,
  ) async {
    emit(state.copyWith(status: VideoVolumeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoVolumeStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoVolumeStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onVolumeChanged(
    VideoVolumeChanged event,
    Emitter<VideoVolumeState> emit,
  ) {
    emit(state.copyWith(volume: event.volume.clamp(0.0, 3.0), muted: false));
  }

  void _onMuteToggled(
    VideoVolumeMuteToggled event,
    Emitter<VideoVolumeState> emit,
  ) {
    emit(state.copyWith(muted: !state.muted));
  }

  Future<void> _onExecute(
    VideoVolumeExecute event,
    Emitter<VideoVolumeState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: VideoVolumeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'volume_$suffix$ext');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final volumeFilter = state.muted ? 'volume=0' : 'volume=${state.volume.toStringAsFixed(2)}';
      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -af "$volumeFilter" -c:v copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg volume adjustment failed');
      }

      emit(state.copyWith(
        status: VideoVolumeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoVolumeStatus.failure,
        errorMessage: 'Volume adjustment failed: $e',
      ));
    }
  }

  void _onReset(VideoVolumeReset event, Emitter<VideoVolumeState> emit) {
    emit(const VideoVolumeState());
  }
}
