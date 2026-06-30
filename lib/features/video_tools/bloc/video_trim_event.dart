part of 'video_trim_bloc.dart';

sealed class VideoTrimEvent extends Equatable {
  const VideoTrimEvent();
  @override
  List<Object?> get props => [];
}

final class VideoTrimFilePicked extends VideoTrimEvent {
  const VideoTrimFilePicked();
}

final class VideoTrimStartChanged extends VideoTrimEvent {
  const VideoTrimStartChanged(this.seconds);
  final double seconds;
  @override
  List<Object?> get props => [seconds];
}

final class VideoTrimEndChanged extends VideoTrimEvent {
  const VideoTrimEndChanged(this.seconds);
  final double seconds;
  @override
  List<Object?> get props => [seconds];
}

final class VideoTrimExecute extends VideoTrimEvent {
  const VideoTrimExecute();
}

final class VideoTrimReset extends VideoTrimEvent {
  const VideoTrimReset();
}
