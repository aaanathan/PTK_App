part of 'video_compress_bloc.dart';

sealed class VideoCompressEvent extends Equatable {
  const VideoCompressEvent();
  @override
  List<Object?> get props => [];
}

final class VideoCompressFilePicked extends VideoCompressEvent {
  const VideoCompressFilePicked();
}

final class VideoCompressQualityChanged extends VideoCompressEvent {
  const VideoCompressQualityChanged(this.quality);
  final VideoCompressQuality quality;
  @override
  List<Object?> get props => [quality];
}

final class VideoCompressExecute extends VideoCompressEvent {
  const VideoCompressExecute();
}

final class VideoCompressReset extends VideoCompressEvent {
  const VideoCompressReset();
}
