part of 'image_filter_bloc.dart';

enum ImageFilterStatus { idle, loading, processing, success, failure }

enum ImageFilterType {
  none,
  grayscale,
  sepia,
  brightness,
  contrast,
  invert,
  emboss,
  sobel,
  blur,
  pixelate,
  vignette,
  monochrome
}

final class ImageFilterState extends Equatable {
  const ImageFilterState({
    this.status = ImageFilterStatus.idle,
    this.inputFile,
    this.filter = ImageFilterType.grayscale,
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.outputFile,
    this.errorMessage,
  });

  final ImageFilterStatus status;
  final File? inputFile;
  final ImageFilterType filter;
  final double brightness;
  final double contrast;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput;

  ImageFilterState copyWith({
    ImageFilterStatus? status,
    File? inputFile,
    ImageFilterType? filter,
    double? brightness,
    double? contrast,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageFilterState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        filter: filter ?? this.filter,
        brightness: brightness ?? this.brightness,
        contrast: contrast ?? this.contrast,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        filter,
        brightness,
        contrast,
        outputFile?.path,
        errorMessage,
      ];
}
