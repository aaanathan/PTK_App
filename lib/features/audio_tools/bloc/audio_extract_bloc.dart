import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_extract_event.dart';
part 'audio_extract_state.dart';

class AudioExtractBloc extends Bloc<AudioExtractEvent, AudioExtractState> {
  AudioExtractBloc() : super(const AudioExtractState()) {
    on<AudioExtractFilePicked>(_onFilePicked);
    on<AudioExtractFormatChanged>(_onFormatChanged);
    on<AudioExtractExecute>(_onExecute);
    on<AudioExtractReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioExtractFilePicked event,
    Emitter<AudioExtractState> emit,
  ) async {
    emit(state.copyWith(status: AudioExtractStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioExtractStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: AudioExtractStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onFormatChanged(
    AudioExtractFormatChanged event,
    Emitter<AudioExtractState> emit,
  ) {
    emit(state.copyWith(targetFormat: event.format));
  }

  Future<void> _onExecute(
    AudioExtractExecute event,
    Emitter<AudioExtractState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioExtractStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        '${baseName}_audio_$suffix.${state.targetFormat}',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final String ffmpegArgs;
      switch (state.targetFormat) {
        case 'mp3':
          ffmpegArgs =
              '-i "${state.inputFile!.path}" -vn -acodec libmp3lame -q:a 2 "$outPath"';
        case 'aac':
          ffmpegArgs =
              '-i "${state.inputFile!.path}" -vn -acodec copy "$outPath"';
        case 'wav':
          ffmpegArgs =
              '-i "${state.inputFile!.path}" -vn "$outPath"';
        default:
          ffmpegArgs =
              '-i "${state.inputFile!.path}" -vn "$outPath"';
      }

      final session = await FFmpegKit.execute(ffmpegArgs);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg audio extraction failed');
      }

      emit(state.copyWith(
        status: AudioExtractStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioExtractStatus.failure,
        errorMessage: 'Extraction failed: $e',
      ));
    }
  }

  void _onReset(AudioExtractReset event, Emitter<AudioExtractState> emit) {
    emit(const AudioExtractState());
  }
}
