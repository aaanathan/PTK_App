part of 'image_flip_bloc.dart';

sealed class ImageFlipEvent extends Equatable {
  const ImageFlipEvent();
  @override
  List<Object?> get props => [];
}

final class ImageFlipFilePicked extends ImageFlipEvent {
  const ImageFlipFilePicked();
}

final class ImageFlipDirectionChanged extends ImageFlipEvent {
  const ImageFlipDirectionChanged(this.direction);
  final FlipDirection direction;
  @override
  List<Object?> get props => [direction];
}

final class ImageFlipExecute extends ImageFlipEvent {
  const ImageFlipExecute();
}

final class ImageFlipReset extends ImageFlipEvent {
  const ImageFlipReset();
}
