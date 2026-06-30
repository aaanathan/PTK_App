part of 'video_trim_bloc.dart';

enum VideoTrimStatus { idle, loading, processing, success, failure }

final class VideoTrimState extends Equatable {
  const VideoTrimState({
    this.status = VideoTrimStatus.idle,
    this.inputFile,
    this.startSeconds = 0.0,
    this.endSeconds = 30.0,
    this.outputFile,
    this.errorMessage,
  });

  final VideoTrimStatus status;
  final File? inputFile;
  final double startSeconds;
  final double endSeconds;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoTrimState copyWith({
    VideoTrimStatus? status,
    File? inputFile,
    double? startSeconds,
    double? endSeconds,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoTrimState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        startSeconds: startSeconds ?? this.startSeconds,
        endSeconds: endSeconds ?? this.endSeconds,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        startSeconds,
        endSeconds,
        outputFile?.path,
        errorMessage,
      ];
}
