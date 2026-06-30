part of 'image_flip_bloc.dart';

enum ImageFlipStatus { idle, loading, processing, success, failure }

enum FlipDirection { horizontal, vertical }

final class ImageFlipState extends Equatable {
  const ImageFlipState({
    this.status = ImageFlipStatus.idle,
    this.inputFile,
    this.direction = FlipDirection.horizontal,
    this.outputFile,
    this.errorMessage,
  });

  final ImageFlipStatus status;
  final File? inputFile;
  final FlipDirection direction;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput;

  ImageFlipState copyWith({
    ImageFlipStatus? status,
    File? inputFile,
    FlipDirection? direction,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageFlipState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        direction: direction ?? this.direction,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, inputFile?.path, direction, outputFile?.path, errorMessage];
}
