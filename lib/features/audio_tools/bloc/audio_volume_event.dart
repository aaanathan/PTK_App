part of 'audio_volume_bloc.dart';

sealed class AudioVolumeEvent extends Equatable {
  const AudioVolumeEvent();
  @override
  List<Object?> get props => [];
}

final class AudioVolumeFilePicked extends AudioVolumeEvent {
  const AudioVolumeFilePicked();
}

final class AudioVolumeChanged extends AudioVolumeEvent {
  const AudioVolumeChanged(this.multiplier);
  final double multiplier;
  @override
  List<Object?> get props => [multiplier];
}

final class AudioVolumeExecute extends AudioVolumeEvent {
  const AudioVolumeExecute();
}

final class AudioVolumeReset extends AudioVolumeEvent {
  const AudioVolumeReset();
}
