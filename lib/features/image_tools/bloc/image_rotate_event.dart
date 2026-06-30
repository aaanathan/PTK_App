part of 'image_rotate_bloc.dart';

sealed class ImageRotateEvent extends Equatable {
  const ImageRotateEvent();
  @override
  List<Object?> get props => [];
}

final class ImageRotateFilePicked extends ImageRotateEvent {
  const ImageRotateFilePicked();
}

final class ImageRotateAngleChanged extends ImageRotateEvent {
  const ImageRotateAngleChanged(this.angle);
  final int angle;
  @override
  List<Object?> get props => [angle];
}

final class ImageRotateExecute extends ImageRotateEvent {
  const ImageRotateExecute();
}

final class ImageRotateReset extends ImageRotateEvent {
  const ImageRotateReset();
}
