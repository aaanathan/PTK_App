import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_reverse_event.dart';
part 'audio_reverse_state.dart';

class AudioReverseBloc extends Bloc<AudioReverseEvent, AudioReverseState> {
  AudioReverseBloc() : super(const AudioReverseState()) {
    on<AudioReverseFilePicked>(_onFilePicked);
    on<AudioReverseExecute>(_onExecute);
    on<AudioReverseReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioReverseFilePicked event,
    Emitter<AudioReverseState> emit,
  ) async {
    emit(state.copyWith(status: AudioReverseStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioReverseStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: AudioReverseStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  Future<void> _onExecute(
    AudioReverseExecute event,
    Emitter<AudioReverseState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioReverseStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        'reversed_$suffix$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -af "areverse" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg reverse failed');
      }

      emit(state.copyWith(
        status: AudioReverseStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioReverseStatus.failure,
        errorMessage: 'Reverse failed: $e',
      ));
    }
  }

  void _onReset(AudioReverseReset event, Emitter<AudioReverseState> emit) {
    emit(const AudioReverseState());
  }
}
