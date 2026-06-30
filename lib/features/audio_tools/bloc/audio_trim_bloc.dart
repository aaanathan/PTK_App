import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'audio_trim_event.dart';
part 'audio_trim_state.dart';

class AudioTrimBloc extends Bloc<AudioTrimEvent, AudioTrimState> {
  AudioTrimBloc() : super(const AudioTrimState()) {
    on<AudioTrimFilePicked>(_onFilePicked);
    on<AudioTrimStartSecondsChanged>(_onStartSecondsChanged);
    on<AudioTrimEndSecondsChanged>(_onEndSecondsChanged);
    on<AudioTrimExecute>(_onExecute);
    on<AudioTrimReset>(_onReset);
  }

  Future<void> _onFilePicked(
    AudioTrimFilePicked event,
    Emitter<AudioTrimState> emit,
  ) async {
    emit(state.copyWith(status: AudioTrimStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: AudioTrimStatus.idle));
      return;
    }
    final file = File(result.files.first.path!);

    // Use FFprobe via FFmpegKit to get duration
    double duration = 0.0;
    try {
      final probe = await FFmpegKit.execute(
        '-i "${file.path}" -hide_banner 2>&1 | grep Duration',
      );
      final output = await probe.getOutput();
      if (output != null) {
        final match = RegExp(r'Duration:\s*(\d+):(\d+):(\d+\.?\d*)').firstMatch(output);
        if (match != null) {
          final h = double.parse(match.group(1)!);
          final m = double.parse(match.group(2)!);
          final s = double.parse(match.group(3)!);
          duration = h * 3600 + m * 60 + s;
        }
      }
    } catch (_) {
      // If duration detection fails, keep 0 and let user set manually
    }

    emit(state.copyWith(
      status: AudioTrimStatus.idle,
      inputFile: file,
      durationSeconds: duration,
      startSeconds: 0.0,
      endSeconds: duration > 0 ? duration.clamp(0.0, 30.0) : 30.0,
    ));
  }

  void _onStartSecondsChanged(
    AudioTrimStartSecondsChanged event,
    Emitter<AudioTrimState> emit,
  ) {
    emit(state.copyWith(startSeconds: event.seconds));
  }

  void _onEndSecondsChanged(
    AudioTrimEndSecondsChanged event,
    Emitter<AudioTrimState> emit,
  ) {
    emit(state.copyWith(endSeconds: event.seconds));
  }

  Future<void> _onExecute(
    AudioTrimExecute event,
    Emitter<AudioTrimState> emit,
  ) async {
    if (state.inputFile == null) return;
    emit(state.copyWith(status: AudioTrimStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        'trim_$suffix$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final start = state.startSeconds;
      final end = state.endSeconds;
      final input = state.inputFile!.path;

      final session = await FFmpegKit.execute(
        '-i "$input" -ss $start -to $end -c copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg trim failed');
      }

      emit(state.copyWith(
        status: AudioTrimStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AudioTrimStatus.failure,
        errorMessage: 'Trim failed: $e',
      ));
    }
  }

  void _onReset(AudioTrimReset event, Emitter<AudioTrimState> emit) {
    emit(const AudioTrimState());
  }
}
