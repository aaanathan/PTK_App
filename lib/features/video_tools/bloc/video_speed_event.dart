part of 'video_speed_bloc.dart';

sealed class VideoSpeedEvent extends Equatable {
  const VideoSpeedEvent();
  @override
  List<Object?> get props => [];
}

final class VideoSpeedFilePicked extends VideoSpeedEvent {
  const VideoSpeedFilePicked();
}

final class VideoSpeedChanged extends VideoSpeedEvent {
  const VideoSpeedChanged(this.speed);
  final double speed;
  @override
  List<Object?> get props => [speed];
}

final class VideoSpeedExecute extends VideoSpeedEvent {
  const VideoSpeedExecute();
}

final class VideoSpeedReset extends VideoSpeedEvent {
  const VideoSpeedReset();
}
