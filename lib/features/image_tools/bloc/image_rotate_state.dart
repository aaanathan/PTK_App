part of 'image_rotate_bloc.dart';

enum ImageRotateStatus { idle, loading, processing, success, failure }

final class ImageRotateState extends Equatable {
  const ImageRotateState({
    this.status = ImageRotateStatus.idle,
    this.inputFile,
    this.angle = 90,
    this.outputFile,
    this.errorMessage,
  });

  final ImageRotateStatus status;
  final File? inputFile;
  final int angle;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput;

  ImageRotateState copyWith({
    ImageRotateStatus? status,
    File? inputFile,
    int? angle,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageRotateState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        angle: angle ?? this.angle,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, angle, outputFile?.path, errorMessage];
}
