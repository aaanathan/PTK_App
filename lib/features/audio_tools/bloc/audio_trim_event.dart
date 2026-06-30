part of 'audio_trim_bloc.dart';

sealed class AudioTrimEvent extends Equatable {
  const AudioTrimEvent();
  @override
  List<Object?> get props => [];
}

final class AudioTrimFilePicked extends AudioTrimEvent {
  const AudioTrimFilePicked();
}

final class AudioTrimStartSecondsChanged extends AudioTrimEvent {
  const AudioTrimStartSecondsChanged(this.seconds);
  final double seconds;
  @override
  List<Object?> get props => [seconds];
}

final class AudioTrimEndSecondsChanged extends AudioTrimEvent {
  const AudioTrimEndSecondsChanged(this.seconds);
  final double seconds;
  @override
  List<Object?> get props => [seconds];
}

final class AudioTrimExecute extends AudioTrimEvent {
  const AudioTrimExecute();
}

final class AudioTrimReset extends AudioTrimEvent {
  const AudioTrimReset();
}
