part of 'video_crop_bloc.dart';

enum VideoCropStatus { idle, loading, processing, success, failure }

final class VideoCropState extends Equatable {
  const VideoCropState({
    this.status = VideoCropStatus.idle,
    this.inputFile,
    this.cropWidth = 1280,
    this.cropHeight = 720,
    this.cropX = 0,
    this.cropY = 0,
    this.outputFile,
    this.errorMessage,
  });

  final VideoCropStatus status;
  final File? inputFile;
  final int cropWidth;
  final int cropHeight;
  final int cropX;
  final int cropY;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoCropState copyWith({
    VideoCropStatus? status,
    File? inputFile,
    int? cropWidth,
    int? cropHeight,
    int? cropX,
    int? cropY,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoCropState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        cropWidth: cropWidth ?? this.cropWidth,
        cropHeight: cropHeight ?? this.cropHeight,
        cropX: cropX ?? this.cropX,
        cropY: cropY ?? this.cropY,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        cropWidth,
        cropHeight,
        cropX,
        cropY,
        outputFile?.path,
        errorMessage,
      ];
}
