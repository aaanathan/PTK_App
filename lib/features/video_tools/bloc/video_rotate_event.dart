part of 'video_rotate_bloc.dart';

sealed class VideoRotateEvent extends Equatable {
  const VideoRotateEvent();
  @override
  List<Object?> get props => [];
}

final class VideoRotateFilePicked extends VideoRotateEvent {
  const VideoRotateFilePicked();
}

final class VideoRotateTransformChanged extends VideoRotateEvent {
  const VideoRotateTransformChanged(this.transform);
  final VideoTransform transform;
  @override
  List<Object?> get props => [transform];
}

final class VideoRotateExecute extends VideoRotateEvent {
  const VideoRotateExecute();
}

final class VideoRotateReset extends VideoRotateEvent {
  const VideoRotateReset();
}
