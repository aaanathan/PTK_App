part of 'video_convert_bloc.dart';

sealed class VideoConvertEvent extends Equatable {
  const VideoConvertEvent();
  @override
  List<Object?> get props => [];
}

final class VideoConvertFilePicked extends VideoConvertEvent {
  const VideoConvertFilePicked();
}

final class VideoConvertFormatChanged extends VideoConvertEvent {
  const VideoConvertFormatChanged(this.format);
  final String format;
  @override
  List<Object?> get props => [format];
}

final class VideoConvertExecute extends VideoConvertEvent {
  const VideoConvertExecute();
}

final class VideoConvertReset extends VideoConvertEvent {
  const VideoConvertReset();
}
