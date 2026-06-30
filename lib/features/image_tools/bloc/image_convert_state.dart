part of 'image_convert_bloc.dart';

enum ImageConvertStatus { idle, loading, processing, success, failure }

final class ImageConvertState extends Equatable {
  const ImageConvertState({
    this.status = ImageConvertStatus.idle,
    this.inputFile,
    this.inputWidth,
    this.inputHeight,
    this.inputSizeBytes,
    this.outputFormat = ImageFormat.png,
    this.outputFile,
    this.errorMessage,
  });

  final ImageConvertStatus status;
  final File? inputFile;
  final int? inputWidth;
  final int? inputHeight;
  final int? inputSizeBytes;
  final ImageFormat outputFormat;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  ImageConvertState copyWith({
    ImageConvertStatus? status,
    File? inputFile,
    int? inputWidth,
    int? inputHeight,
    int? inputSizeBytes,
    ImageFormat? outputFormat,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageConvertState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        inputWidth: inputWidth ?? this.inputWidth,
        inputHeight: inputHeight ?? this.inputHeight,
        inputSizeBytes: inputSizeBytes ?? this.inputSizeBytes,
        outputFormat: outputFormat ?? this.outputFormat,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        inputWidth,
        inputHeight,
        inputSizeBytes,
        outputFormat,
        outputFile?.path,
        errorMessage,
      ];
}
