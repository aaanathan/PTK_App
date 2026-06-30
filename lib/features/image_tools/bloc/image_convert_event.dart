part of 'image_convert_bloc.dart';

sealed class ImageConvertEvent extends Equatable {
  const ImageConvertEvent();
  @override
  List<Object?> get props => [];
}

final class ImageConvertFilePicked extends ImageConvertEvent {
  const ImageConvertFilePicked();
}

final class ImageConvertFormatChanged extends ImageConvertEvent {
  const ImageConvertFormatChanged(this.format);
  final ImageFormat format;
  @override
  List<Object?> get props => [format];
}

final class ImageConvertExecute extends ImageConvertEvent {
  const ImageConvertExecute();
}

final class ImageConvertReset extends ImageConvertEvent {
  const ImageConvertReset();
}
