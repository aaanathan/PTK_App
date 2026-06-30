import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_merge_event.dart';
part 'video_merge_state.dart';

class VideoMergeBloc extends Bloc<VideoMergeEvent, VideoMergeState> {
  VideoMergeBloc() : super(const VideoMergeState()) {
    on<VideoMergeFilesAdded>(_onFilesAdded);
    on<VideoMergeFileRemoved>(_onFileRemoved);
    on<VideoMergeExecute>(_onExecute);
    on<VideoMergeReset>(_onReset);
  }

  Future<void> _onFilesAdded(
    VideoMergeFilesAdded event,
    Emitter<VideoMergeState> emit,
  ) async {
    emit(state.copyWith(status: VideoMergeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoMergeStatus.idle));
      return;
    }
    final newFiles = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();
    emit(state.copyWith(
      status: VideoMergeStatus.idle,
      inputFiles: [...state.inputFiles, ...newFiles],
    ));
  }

  void _onFileRemoved(
    VideoMergeFileRemoved event,
    Emitter<VideoMergeState> emit,
  ) {
    final updated = List<File>.from(state.inputFiles)..removeAt(event.index);
    emit(state.copyWith(inputFiles: updated));
  }

  Future<void> _onExecute(
    VideoMergeExecute event,
    Emitter<VideoMergeState> emit,
  ) async {
    if (!state.canMerge) return;
    emit(state.copyWith(status: VideoMergeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final videoDir = p.join(tempDir.path, 'ptk_video');
      await Directory(videoDir).create(recursive: true);

      // Write concat list file
      final listPath = p.join(videoDir, 'concat_$suffix.txt');
      final listContent = state.inputFiles
          .map((f) => "file '${f.path}'")
          .join('\n');
      await File(listPath).writeAsString(listContent);

      final outPath = p.join(videoDir, 'merge_$suffix.mp4');

      final session = await FFmpegKit.execute(
        '-f concat -safe 0 -i "$listPath" -c copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg failed: $output');
      }

      emit(state.copyWith(
        status: VideoMergeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoMergeStatus.failure,
        errorMessage: 'Merge failed: $e',
      ));
    }
  }

  void _onReset(VideoMergeReset event, Emitter<VideoMergeState> emit) {
    emit(const VideoMergeState());
  }
}
