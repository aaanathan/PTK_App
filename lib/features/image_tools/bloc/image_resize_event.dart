part of 'image_resize_bloc.dart';

sealed class ImageResizeEvent extends Equatable {
  const ImageResizeEvent();
  @override
  List<Object?> get props => [];
}

final class ImageResizeFilePicked extends ImageResizeEvent {
  const ImageResizeFilePicked();
}

final class ImageResizeWidthChanged extends ImageResizeEvent {
  const ImageResizeWidthChanged(this.width);
  final int width;
  @override
  List<Object?> get props => [width];
}

final class ImageResizeHeightChanged extends ImageResizeEvent {
  const ImageResizeHeightChanged(this.height);
  final int height;
  @override
  List<Object?> get props => [height];
}

final class ImageResizeLockAspectToggled extends ImageResizeEvent {
  const ImageResizeLockAspectToggled();
}

final class ImageResizeExecute extends ImageResizeEvent {
  const ImageResizeExecute();
}

final class ImageResizePreviewExecute extends ImageResizeEvent {
  const ImageResizePreviewExecute();
}

final class ImageResizeReset extends ImageResizeEvent {
  const ImageResizeReset();
}

final class ImageResizePresetChanged extends ImageResizeEvent {
  const ImageResizePresetChanged(this.preset);
  final ResizePreset preset;
  @override
  List<Object?> get props => [preset];
}
