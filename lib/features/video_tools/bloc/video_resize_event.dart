part of 'video_resize_bloc.dart';

sealed class VideoResizeEvent extends Equatable {
  const VideoResizeEvent();
  @override
  List<Object?> get props => [];
}

final class VideoResizeFilePicked extends VideoResizeEvent {
  const VideoResizeFilePicked();
}

final class VideoResizePresetChanged extends VideoResizeEvent {
  const VideoResizePresetChanged(this.preset);
  final String preset;
  @override
  List<Object?> get props => [preset];
}

final class VideoResizeExecute extends VideoResizeEvent {
  const VideoResizeExecute();
}

final class VideoResizeReset extends VideoResizeEvent {
  const VideoResizeReset();
}
