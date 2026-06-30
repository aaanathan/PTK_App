part of 'image_filter_bloc.dart';

sealed class ImageFilterEvent extends Equatable {
  const ImageFilterEvent();
  @override
  List<Object?> get props => [];
}

final class ImageFilterFilePicked extends ImageFilterEvent {
  const ImageFilterFilePicked();
}

final class ImageFilterTypeChanged extends ImageFilterEvent {
  const ImageFilterTypeChanged(this.filter);
  final ImageFilterType filter;
  @override
  List<Object?> get props => [filter];
}

final class ImageFilterBrightnessChanged extends ImageFilterEvent {
  const ImageFilterBrightnessChanged(this.value);
  final double value;
  @override
  List<Object?> get props => [value];
}

final class ImageFilterContrastChanged extends ImageFilterEvent {
  const ImageFilterContrastChanged(this.value);
  final double value;
  @override
  List<Object?> get props => [value];
}

final class ImageFilterExecute extends ImageFilterEvent {
  const ImageFilterExecute();
}

final class ImageFilterReset extends ImageFilterEvent {
  const ImageFilterReset();
}
