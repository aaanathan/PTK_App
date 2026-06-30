part of 'image_eraser_bloc.dart';

sealed class ImageEraserEvent extends Equatable {
  const ImageEraserEvent();
  @override
  List<Object?> get props => [];
}

final class ImageEraserFilePicked extends ImageEraserEvent {
  const ImageEraserFilePicked();
}

final class ImageEraserToleranceChanged extends ImageEraserEvent {
  const ImageEraserToleranceChanged(this.tolerance);
  final double tolerance;
  @override
  List<Object?> get props => [tolerance];
}

final class ImageEraserColorPresetChanged extends ImageEraserEvent {
  const ImageEraserColorPresetChanged(this.preset, {this.customColor});
  final String preset;
  final List<int>? customColor;

  @override
  List<Object?> get props => [preset, customColor];
}

final class ImageEraserExecute extends ImageEraserEvent {
  const ImageEraserExecute();
}

final class ImageEraserPreviewExecute extends ImageEraserEvent {
  const ImageEraserPreviewExecute();
}

final class ImageEraserReset extends ImageEraserEvent {
  const ImageEraserReset();
}

final class ImageEraserEyeDropperToggled extends ImageEraserEvent {
  const ImageEraserEyeDropperToggled(this.isActive);
  final bool isActive;

  @override
  List<Object?> get props => [isActive];
}

final class ImageEraserSampleColorAt extends ImageEraserEvent {
  const ImageEraserSampleColorAt({
    required this.localX,
    required this.localY,
    required this.boxWidth,
    required this.boxHeight,
  });

  final double localX;
  final double localY;
  final double boxWidth;
  final double boxHeight;

  @override
  List<Object?> get props => [localX, localY, boxWidth, boxHeight];
}
