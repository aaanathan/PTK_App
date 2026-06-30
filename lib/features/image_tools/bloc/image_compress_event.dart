part of 'image_compress_bloc.dart';

sealed class ImageCompressEvent extends Equatable {
  const ImageCompressEvent();
  @override
  List<Object?> get props => [];
}

final class ImageCompressFilePicked extends ImageCompressEvent {
  const ImageCompressFilePicked();
}

final class ImageCompressQualityChanged extends ImageCompressEvent {
  const ImageCompressQualityChanged(this.quality);
  final int quality;
  @override
  List<Object?> get props => [quality];
}

final class ImageCompressExecute extends ImageCompressEvent {
  const ImageCompressExecute();
}

final class ImageCompressPreviewExecute extends ImageCompressEvent {
  const ImageCompressPreviewExecute();
}

final class ImageCompressReset extends ImageCompressEvent {
  const ImageCompressReset();
}
