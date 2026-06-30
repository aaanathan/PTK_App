part of 'video_speed_bloc.dart';

enum VideoSpeedStatus { idle, loading, processing, success, failure }

final class VideoSpeedState extends Equatable {
  const VideoSpeedState({
    this.status = VideoSpeedStatus.idle,
    this.inputFile,
    this.speed = 1.0,
    this.outputFile,
    this.errorMessage,
  });

  final VideoSpeedStatus status;
  final File? inputFile;
  final double speed;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoSpeedState copyWith({
    VideoSpeedStatus? status,
    File? inputFile,
    double? speed,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoSpeedState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        speed: speed ?? this.speed,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, speed, outputFile?.path, errorMessage];
}
