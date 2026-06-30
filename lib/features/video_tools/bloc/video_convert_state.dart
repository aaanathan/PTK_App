part of 'video_convert_bloc.dart';

enum VideoConvertStatus { idle, loading, processing, success, failure }

final class VideoConvertState extends Equatable {
  const VideoConvertState({
    this.status = VideoConvertStatus.idle,
    this.inputFile,
    this.targetFormat = 'mp4',
    this.outputFile,
    this.errorMessage,
  });

  final VideoConvertStatus status;
  final File? inputFile;
  final String targetFormat;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  static const supportedFormats = ['mp4', 'mkv', 'avi', 'mov', 'webm'];

  VideoConvertState copyWith({
    VideoConvertStatus? status,
    File? inputFile,
    String? targetFormat,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoConvertState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        targetFormat: targetFormat ?? this.targetFormat,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, targetFormat, outputFile?.path, errorMessage];
}
