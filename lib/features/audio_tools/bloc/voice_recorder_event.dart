part of 'voice_recorder_bloc.dart';

sealed class VoiceRecorderEvent extends Equatable {
  const VoiceRecorderEvent();
  @override
  List<Object?> get props => [];
}

final class VoiceRecorderStartRecording extends VoiceRecorderEvent {
  const VoiceRecorderStartRecording();
}

final class VoiceRecorderStopRecording extends VoiceRecorderEvent {
  const VoiceRecorderStopRecording();
}

final class VoiceRecorderTick extends VoiceRecorderEvent {
  const VoiceRecorderTick();
}

final class VoiceRecorderReset extends VoiceRecorderEvent {
  const VoiceRecorderReset();
}
