import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_volume_event.dart';
part 'audio_volume_state.dart';

class AudioVolumeBloc extends Bloc<AudioVolumeEvent, AudioVolumeState> {
  AudioVolumeBloc() : super(const AudioVolumeState()) {
    on<AudioVolumeFilePicked>(_onFilePicked);
    on<AudioVolumeChanged>(_onVolumeChanged);
    on<AudioVolumeExecute>(_onExecute);
    on<AudioVolumeReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioVolumeFilePicked event,
    Emitter<AudioVolumeState> emit,
  ) async {
    emit(state.copyWith(status: AudioVolumeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioVolumeStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: AudioVolumeStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onVolumeChanged(
    AudioVolumeChanged event,
    Emitter<AudioVolumeState> emit,
  ) {
    emit(state.copyWith(
      volumeMultiplier: event.multiplier.clamp(0.1, 3.0),
    ));
  }

  Future<void> _onExecute(
    AudioVolumeExecute event,
    Emitter<AudioVolumeState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioVolumeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        'volume_$suffix$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final multiplier = state.volumeMultiplier.toStringAsFixed(2);
      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -af "volume=$multiplier" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg volume adjustment failed');
      }

      emit(state.copyWith(
        status: AudioVolumeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioVolumeStatus.failure,
        errorMessage: 'Volume adjustment failed: $e',
      ));
    }
  }

  void _onReset(AudioVolumeReset event, Emitter<AudioVolumeState> emit) {
    emit(const AudioVolumeState());
  }
}
