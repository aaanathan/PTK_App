import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_speed_event.dart';
part 'audio_speed_state.dart';

class AudioSpeedBloc extends Bloc<AudioSpeedEvent, AudioSpeedState> {
  AudioSpeedBloc() : super(const AudioSpeedState()) {
    on<AudioSpeedFilePicked>(_onFilePicked);
    on<AudioSpeedChanged>(_onSpeedChanged);
    on<AudioSpeedExecute>(_onExecute);
    on<AudioSpeedReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioSpeedFilePicked event,
    Emitter<AudioSpeedState> emit,
  ) async {
    emit(state.copyWith(status: AudioSpeedStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioSpeedStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: AudioSpeedStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onSpeedChanged(
    AudioSpeedChanged event,
    Emitter<AudioSpeedState> emit,
  ) {
    emit(state.copyWith(speed: event.speed.clamp(0.5, 2.0)));
  }

  Future<void> _onExecute(
    AudioSpeedExecute event,
    Emitter<AudioSpeedState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioSpeedStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        'speed_$suffix$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final speed = state.speed.toStringAsFixed(2);
      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -af "atempo=$speed" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg speed change failed');
      }

      emit(state.copyWith(
        status: AudioSpeedStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioSpeedStatus.failure,
        errorMessage: 'Speed change failed: $e',
      ));
    }
  }

  void _onReset(AudioSpeedReset event, Emitter<AudioSpeedState> emit) {
    emit(const AudioSpeedState());
  }
}
