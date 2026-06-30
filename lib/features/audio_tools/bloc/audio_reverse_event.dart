part of 'audio_reverse_bloc.dart';

sealed class AudioReverseEvent extends Equatable {
  const AudioReverseEvent();
  @override
  List<Object?> get props => [];
}

final class AudioReverseFilePicked extends AudioReverseEvent {
  const AudioReverseFilePicked();
}

final class AudioReverseExecute extends AudioReverseEvent {
  const AudioReverseExecute();
}

final class AudioReverseReset extends AudioReverseEvent {
  const AudioReverseReset();
}
