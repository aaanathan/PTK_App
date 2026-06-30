part of 'video_crop_bloc.dart';

sealed class VideoCropEvent extends Equatable {
  const VideoCropEvent();
  @override
  List<Object?> get props => [];
}

final class VideoCropFilePicked extends VideoCropEvent {
  const VideoCropFilePicked();
}

final class VideoCropWidthChanged extends VideoCropEvent {
  const VideoCropWidthChanged(this.width);
  final int width;
  @override
  List<Object?> get props => [width];
}

final class VideoCropHeightChanged extends VideoCropEvent {
  const VideoCropHeightChanged(this.height);
  final int height;
  @override
  List<Object?> get props => [height];
}

final class VideoCropXChanged extends VideoCropEvent {
  const VideoCropXChanged(this.x);
  final int x;
  @override
  List<Object?> get props => [x];
}

final class VideoCropYChanged extends VideoCropEvent {
  const VideoCropYChanged(this.y);
  final int y;
  @override
  List<Object?> get props => [y];
}

final class VideoCropExecute extends VideoCropEvent {
  const VideoCropExecute();
}

final class VideoCropReset extends VideoCropEvent {
  const VideoCropReset();
}
