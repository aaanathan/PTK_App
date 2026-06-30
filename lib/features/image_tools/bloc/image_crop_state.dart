part of 'image_crop_bloc.dart';

enum ImageCropStatus { idle, loading, processing, success, previewSuccess, failure }

final class ImageCropState extends Equatable {
  const ImageCropState({
    this.status = ImageCropStatus.idle,
    this.inputFile,
    this.originalWidth,
    this.originalHeight,
    this.outputFile,
    this.previewFile,
    this.errorMessage,
  });

  final ImageCropStatus status;
  final File? inputFile;
  final int? originalWidth;
  final int? originalHeight;
  final File? outputFile;
  final File? previewFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  ImageCropState copyWith({
    ImageCropStatus? status,
    File? inputFile,
    int? originalWidth,
    int? originalHeight,
    File? outputFile,
    File? previewFile,
    String? errorMessage,
  }) =>
      ImageCropState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        originalWidth: originalWidth ?? this.originalWidth,
        originalHeight: originalHeight ?? this.originalHeight,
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
        outputFile?.path,
        previewFile?.path,
        errorMessage,
      ];
}
