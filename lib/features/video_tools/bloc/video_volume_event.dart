part of 'video_volume_bloc.dart';

sealed class VideoVolumeEvent extends Equatable {
  const VideoVolumeEvent();
  @override
  List<Object?> get props => [];
}

final class VideoVolumeFilePicked extends VideoVolumeEvent {
  const VideoVolumeFilePicked();
}

final class VideoVolumeChanged extends VideoVolumeEvent {
  const VideoVolumeChanged(this.volume);
  final double volume;
  @override
  List<Object?> get props => [volume];
}

final class VideoVolumeMuteToggled extends VideoVolumeEvent {
  const VideoVolumeMuteToggled();
}

final class VideoVolumeExecute extends VideoVolumeEvent {
  const VideoVolumeExecute();
}

final class VideoVolumeReset extends VideoVolumeEvent {
  const VideoVolumeReset();
}
