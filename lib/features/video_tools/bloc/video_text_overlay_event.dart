part of 'video_text_overlay_bloc.dart';

sealed class VideoTextOverlayEvent extends Equatable {
  const VideoTextOverlayEvent();
  @override
  List<Object?> get props => [];
}

final class VideoTextOverlayFilePicked extends VideoTextOverlayEvent {
  const VideoTextOverlayFilePicked();
}

final class VideoTextOverlayTextChanged extends VideoTextOverlayEvent {
  const VideoTextOverlayTextChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

final class VideoTextOverlayPositionChanged extends VideoTextOverlayEvent {
  const VideoTextOverlayPositionChanged(this.position);
  final VideoTextPosition position;
  @override
  List<Object?> get props => [position];
}

final class VideoTextOverlayFontSizeChanged extends VideoTextOverlayEvent {
  const VideoTextOverlayFontSizeChanged(this.size);
  final double size;
  @override
  List<Object?> get props => [size];
}

final class VideoTextOverlayExecute extends VideoTextOverlayEvent {
  const VideoTextOverlayExecute();
}

final class VideoTextOverlayReset extends VideoTextOverlayEvent {
  const VideoTextOverlayReset();
}
