part of 'image_resize_bloc.dart';

enum ImageResizeStatus { idle, loading, processing, success, previewSuccess, failure }

enum ResizePreset {
  custom,
  indianPassport,
  square,
  circle,
}

final class ImageResizeState extends Equatable {
  const ImageResizeState({
    this.status = ImageResizeStatus.idle,
    this.inputFile,
    this.originalWidth,
    this.originalHeight,
    this.targetWidth,
    this.targetHeight,
    this.lockAspect = true,
    this.preset = ResizePreset.custom,
    this.outputFile,
    this.previewFile,
    this.errorMessage,
  });

  final ImageResizeStatus status;
  final File? inputFile;
  final int? originalWidth;
  final int? originalHeight;
  final int? targetWidth;
  final int? targetHeight;
  final bool lockAspect;
  final ResizePreset preset;
  final File? outputFile;
  final File? previewFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  double get targetAspectRatio {
    switch (preset) {
      case ResizePreset.custom:
        return (originalWidth != null && originalHeight != null && originalHeight! > 0)
            ? originalWidth! / originalHeight!
            : 1.0;
      case ResizePreset.indianPassport:
        return 350.0 / 450.0;
      case ResizePreset.square:
      case ResizePreset.circle:
        return 1.0;
    }
  }

  int targetWidthForHeight(int h) => (h * targetAspectRatio).round();
  int targetHeightForWidth(int w) => (w / targetAspectRatio).round();

  ImageResizeState copyWith({
    ImageResizeStatus? status,
    File? inputFile,
    int? originalWidth,
    int? originalHeight,
    int? targetWidth,
    int? targetHeight,
    bool? lockAspect,
    ResizePreset? preset,
    File? outputFile,
    File? previewFile,
    String? errorMessage,
  }) =>
      ImageResizeState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        originalWidth: originalWidth ?? this.originalWidth,
        originalHeight: originalHeight ?? this.originalHeight,
        targetWidth: targetWidth ?? this.targetWidth,
        targetHeight: targetHeight ?? this.targetHeight,
        lockAspect: lockAspect ?? this.lockAspect,
        preset: preset ?? this.preset,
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
        targetWidth,
        targetHeight,
        lockAspect,
        preset,
        outputFile?.path,
        previewFile?.path,
        errorMessage,
      ];
}
