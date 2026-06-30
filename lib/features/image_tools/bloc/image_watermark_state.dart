part of 'image_watermark_bloc.dart';

enum ImageWatermarkStatus { idle, loading, processing, success, failure }

enum WatermarkPosition {
  topLeft('Top Left'),
  topRight('Top Right'),
  center('Center'),
  bottomLeft('Bottom Left'),
  bottomRight('Bottom Right');

  const WatermarkPosition(this.label);
  final String label;
}

final class ImageWatermarkState extends Equatable {
  const ImageWatermarkState({
    this.status = ImageWatermarkStatus.idle,
    this.inputFile,
    this.watermarkText = 'CONFIDENTIAL',
    this.opacity = 0.5,
    this.position = WatermarkPosition.center,
    this.outputFile,
    this.errorMessage,
  });

  final ImageWatermarkStatus status;
  final File? inputFile;
  final String watermarkText;
  final double opacity;
  final WatermarkPosition position;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get isReady => hasInput && watermarkText.trim().isNotEmpty;

  ImageWatermarkState copyWith({
    ImageWatermarkStatus? status,
    File? inputFile,
    String? watermarkText,
    double? opacity,
    WatermarkPosition? position,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageWatermarkState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        watermarkText: watermarkText ?? this.watermarkText,
        opacity: opacity ?? this.opacity,
        position: position ?? this.position,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, inputFile?.path, watermarkText, opacity, position, outputFile?.path, errorMessage];
}
