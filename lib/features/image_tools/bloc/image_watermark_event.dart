part of 'image_watermark_bloc.dart';

sealed class ImageWatermarkEvent extends Equatable {
  const ImageWatermarkEvent();
  @override
  List<Object?> get props => [];
}

final class ImageWatermarkFilePicked extends ImageWatermarkEvent {
  const ImageWatermarkFilePicked();
}

final class ImageWatermarkTextChanged extends ImageWatermarkEvent {
  const ImageWatermarkTextChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

final class ImageWatermarkOpacityChanged extends ImageWatermarkEvent {
  const ImageWatermarkOpacityChanged(this.opacity);
  final double opacity;
  @override
  List<Object?> get props => [opacity];
}

final class ImageWatermarkPositionChanged extends ImageWatermarkEvent {
  const ImageWatermarkPositionChanged(this.position);
  final WatermarkPosition position;
  @override
  List<Object?> get props => [position];
}

final class ImageWatermarkExecute extends ImageWatermarkEvent {
  const ImageWatermarkExecute();
}

final class ImageWatermarkReset extends ImageWatermarkEvent {
  const ImageWatermarkReset();
}
