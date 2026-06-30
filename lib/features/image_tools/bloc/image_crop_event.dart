part of 'image_crop_bloc.dart';

sealed class ImageCropEvent extends Equatable {
  const ImageCropEvent();
  @override
  List<Object?> get props => [];
}

final class ImageCropFilePicked extends ImageCropEvent {
  const ImageCropFilePicked();
}

final class ImageCropExecute extends ImageCropEvent {
  const ImageCropExecute({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final int x;
  final int y;
  final int width;
  final int height;

  @override
  List<Object?> get props => [x, y, width, height];
}

final class ImageCropPreviewExecute extends ImageCropEvent {
  const ImageCropPreviewExecute({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final int x;
  final int y;
  final int width;
  final int height;

  @override
  List<Object?> get props => [x, y, width, height];
}

final class ImageCropReset extends ImageCropEvent {
  const ImageCropReset();
}
