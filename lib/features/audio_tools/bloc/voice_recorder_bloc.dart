import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

part 'voice_recorder_event.dart';
part 'voice_recorder_state.dart';

class VoiceRecorderBloc extends Bloc<VoiceRecorderEvent, VoiceRecorderState> {
  VoiceRecorderBloc() : super(const VoiceRecorderState()) {
    on<VoiceRecorderStartRecording>(_onStartRecording);
    on<VoiceRecorderStopRecording>(_onStopRecording);
    on<VoiceRecorderTick>(_onTick);
    on<VoiceRecorderReset>(_onReset);
  }

  final _recorder = AudioRecorder();
  Timer? _timer;

  Future<void> _onStartRecording(
    VoiceRecorderStartRecording event,
    Emitter<VoiceRecorderState> emit,
  ) async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        emit(state.copyWith(
          status: VoiceRecorderStatus.failure,
          errorMessage: 'Microphone permission denied',
        ));
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(
        tempDir.path,
        'ptk_audio',
        'recording_$suffix.m4a',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      await _recorder.start(const RecordConfig(), path: outPath);

      emit(state.copyWith(
        status: VoiceRecorderStatus.recording,
        durationSeconds: 0,
      ));

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        add(const VoiceRecorderTick());
      });
    } catch (e) {
      emit(state.copyWith(
        status: VoiceRecorderStatus.failure,
        errorMessage: 'Failed to start recording: $e',
      ));
    }
  }

  Future<void> _onStopRecording(
    VoiceRecorderStopRecording event,
    Emitter<VoiceRecorderState> emit,
  ) async {
    _timer?.cancel();
    _timer = null;

    try {
      final path = await _recorder.stop();
      if (path == null) {
        emit(state.copyWith(
          status: VoiceRecorderStatus.failure,
          errorMessage: 'Recording path was null',
        ));
        return;
      }

      emit(state.copyWith(
        status: VoiceRecorderStatus.success,
        outputFile: File(path),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VoiceRecorderStatus.failure,
        errorMessage: 'Failed to stop recording: $e',
      ));
    }
  }

  void _onTick(VoiceRecorderTick event, Emitter<VoiceRecorderState> emit) {
    emit(state.copyWith(durationSeconds: state.durationSeconds + 1));
  }

  Future<void> _onReset(
    VoiceRecorderReset event,
    Emitter<VoiceRecorderState> emit,
  ) async {
    _timer?.cancel();
    _timer = null;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    emit(const VoiceRecorderState());
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _recorder.dispose();
    return super.close();
  }
}
