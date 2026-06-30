import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_convert_event.dart';
part 'audio_convert_state.dart';

class AudioConvertBloc extends Bloc<AudioConvertEvent, AudioConvertState> {
  AudioConvertBloc() : super(const AudioConvertState()) {
    on<AudioConvertFilePicked>(_onFilePicked);
    on<AudioConvertFormatChanged>(_onFormatChanged);
    on<AudioConvertExecute>(_onExecute);
    on<AudioConvertReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioConvertFilePicked event,
    Emitter<AudioConvertState> emit,
  ) async {
    emit(state.copyWith(status: AudioConvertStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'flac', 'ogg', 'm4a'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioConvertStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: AudioConvertStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onFormatChanged(
    AudioConvertFormatChanged event,
    Emitter<AudioConvertState> emit,
  ) {
    emit(state.copyWith(targetFormat: event.format));
  }

  Future<void> _onExecute(
    AudioConvertExecute event,
    Emitter<AudioConvertState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioConvertStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        '${baseName}_converted_$suffix.${state.targetFormat}',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg conversion failed');
      }

      emit(state.copyWith(
        status: AudioConvertStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioConvertStatus.failure,
        errorMessage: 'Conversion failed: $e',
      ));
    }
  }

  void _onReset(AudioConvertReset event, Emitter<AudioConvertState> emit) {
    emit(const AudioConvertState());
  }
}
