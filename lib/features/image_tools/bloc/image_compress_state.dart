part of 'image_compress_bloc.dart';

enum ImageCompressStatus { idle, loading, processing, success, previewSuccess, failure }

final class ImageCompressState extends Equatable {
  const ImageCompressState({
    this.status = ImageCompressStatus.idle,
    this.inputFile,
    this.inputSizeBytes,
    this.quality = 75,
    this.outputFile,
    this.outputSizeBytes,
    this.previewFile,
    this.errorMessage,
  });

  final ImageCompressStatus status;
  final File? inputFile;
  final int? inputSizeBytes;
  final int quality;
  final File? outputFile;
  final int? outputSizeBytes;
  final File? previewFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  int get savingsPercent {
    if (inputSizeBytes == null || outputSizeBytes == null || inputSizeBytes! == 0) return 0;
    return (((inputSizeBytes! - outputSizeBytes!) / inputSizeBytes!) * 100).round().clamp(0, 100);
  }

  ImageCompressState copyWith({
    ImageCompressStatus? status,
    File? inputFile,
    int? inputSizeBytes,
    int? quality,
    File? outputFile,
    int? outputSizeBytes,
    File? previewFile,
    String? errorMessage,
  }) =>
      ImageCompressState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        inputSizeBytes: inputSizeBytes ?? this.inputSizeBytes,
        quality: quality ?? this.quality,
        outputFile: outputFile ?? this.outputFile,
        outputSizeBytes: outputSizeBytes ?? this.outputSizeBytes,
        previewFile: previewFile ?? this.previewFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        inputSizeBytes,
        quality,
        outputFile?.path,
        outputSizeBytes,
        previewFile?.path,
        errorMessage,
      ];
}
