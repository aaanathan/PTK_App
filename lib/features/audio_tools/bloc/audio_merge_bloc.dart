import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_merge_event.dart';
part 'audio_merge_state.dart';

class AudioMergeBloc extends Bloc<AudioMergeEvent, AudioMergeState> {
  AudioMergeBloc() : super(const AudioMergeState()) {
    on<AudioMergeFilesAdded>(_onFilesAdded);
    on<AudioMergeFileRemoved>(_onFileRemoved);
    on<AudioMergeExecute>(_onExecute);
    on<AudioMergeReset>(_onReset);
  }

  Future<void> _onFilesAdded(
    AudioMergeFilesAdded event,
    Emitter<AudioMergeState> emit,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) return;

    final newFiles = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();

    emit(state.copyWith(
      inputFiles: [...state.inputFiles, ...newFiles],
    ));
  }

  void _onFileRemoved(
    AudioMergeFileRemoved event,
    Emitter<AudioMergeState> emit,
  ) {
    final updated = List<File>.from(state.inputFiles)..removeAt(event.index);
    emit(state.copyWith(inputFiles: updated));
  }

  Future<void> _onExecute(
    AudioMergeExecute event,
    Emitter<AudioMergeState> emit,
  ) async {
    if (state.inputFiles.length < 2) return;
    emit(state.copyWith(status: AudioMergeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final audioDir = p.join(tempDir.path, 'ptk_audio');
      await Directory(audioDir).create(recursive: true);

      final suffix = const Uuid().v4().substring(0, 8);
      final listPath = p.join(audioDir, 'concat_$suffix.txt');
      final outPath = p.join(audioDir, 'merged_$suffix.mp3');

      // Write concat file
      final listFile = File(listPath);
      final lines = state.inputFiles.map((f) => "file '${f.path}'").join('\n');
      await listFile.writeAsString(lines);

      final session = await FFmpegKit.execute(
        '-f concat -safe 0 -i "$listPath" -c copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg merge failed');
      }

      emit(state.copyWith(
        status: AudioMergeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioMergeStatus.failure,
        errorMessage: 'Merge failed: $e',
      ));
    }
  }

  void _onReset(AudioMergeReset event, Emitter<AudioMergeState> emit) {
    emit(const AudioMergeState());
  }
}
