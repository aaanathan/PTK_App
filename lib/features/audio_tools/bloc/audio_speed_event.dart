part of 'audio_speed_bloc.dart';

sealed class AudioSpeedEvent extends Equatable {
  const AudioSpeedEvent();
  @override
  List<Object?> get props => [];
}

final class AudioSpeedFilePicked extends AudioSpeedEvent {
  const AudioSpeedFilePicked();
}

final class AudioSpeedChanged extends AudioSpeedEvent {
  const AudioSpeedChanged(this.speed);
  final double speed;
  @override
  List<Object?> get props => [speed];
}

final class AudioSpeedExecute extends AudioSpeedEvent {
  const AudioSpeedExecute();
}

final class AudioSpeedReset extends AudioSpeedEvent {
  const AudioSpeedReset();
}
