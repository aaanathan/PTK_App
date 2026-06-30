part of 'image_eraser_bloc.dart';

enum ImageEraserStatus { idle, loading, processing, success, previewSuccess, failure }

final class ImageEraserState extends Equatable {
  const ImageEraserState({
    this.status = ImageEraserStatus.idle,
    this.inputFile,
    this.originalWidth,
    this.originalHeight,
    this.tolerance = 15.0,
    this.preset = 'auto',
    this.detectedColor = const [255, 255, 255],
    this.isEyeDropperActive = false,
    this.outputFile,
    this.previewFile,
    this.errorMessage,
  });

  final ImageEraserStatus status;
  final File? inputFile;
  final int? originalWidth;
  final int? originalHeight;
  final double tolerance;
  final String preset;
  final List<int> detectedColor;
  final bool isEyeDropperActive;
  final File? outputFile;
  final File? previewFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  List<int> get targetColor {
    return switch (preset) {
      'white' => const [255, 255, 255],
      'black' => const [0, 0, 0],
      'green' => const [0, 255, 0],
      _ => detectedColor,
    };
  }

  ImageEraserState copyWith({
    ImageEraserStatus? status,
    File? inputFile,
    int? originalWidth,
    int? originalHeight,
    double? tolerance,
    String? preset,
    List<int>? detectedColor,
    bool? isEyeDropperActive,
    File? outputFile,
    File? previewFile,
    String? errorMessage,
  }) =>
      ImageEraserState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        originalWidth: originalWidth ?? this.originalWidth,
        originalHeight: originalHeight ?? this.originalHeight,
        tolerance: tolerance ?? this.tolerance,
        preset: preset ?? this.preset,
        detectedColor: detectedColor ?? this.detectedColor,
        isEyeDropperActive: isEyeDropperActive ?? this.isEyeDropperActive,
        outputFile: outputFile ?? this.outputFile,
        previewFile: previewFile ?? this.previewFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        originalWidth,
        originalHeight,
        tolerance,
        preset,
        detectedColor,
        isEyeDropperActive,
        outputFile?.path,
        previewFile?.path,
        errorMessage,
      ];
}
