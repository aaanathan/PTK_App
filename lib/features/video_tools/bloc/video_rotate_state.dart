part of 'video_rotate_bloc.dart';

enum VideoRotateStatus { idle, loading, processing, success, failure }

enum VideoTransform { rotate90, rotate180, rotate270, flipH, flipV }

extension VideoTransformLabel on VideoTransform {
  String get label => switch (this) {
        VideoTransform.rotate90 => 'Rotate 90°',
        VideoTransform.rotate180 => 'Rotate 180°',
        VideoTransform.rotate270 => 'Rotate 270°',
        VideoTransform.flipH => 'Flip Horizontal',
        VideoTransform.flipV => 'Flip Vertical',
      };

  String get ffmpegFilter => switch (this) {
        VideoTransform.rotate90 => 'transpose=1',
        VideoTransform.rotate180 => 'transpose=2,transpose=2',
        VideoTransform.rotate270 => 'transpose=2',
        VideoTransform.flipH => 'hflip',
        VideoTransform.flipV => 'vflip',
      };
}

final class VideoRotateState extends Equatable {
  const VideoRotateState({
    this.status = VideoRotateStatus.idle,
    this.inputFile,
    this.transform = VideoTransform.rotate90,
    this.outputFile,
    this.errorMessage,
  });

  final VideoRotateStatus status;
  final File? inputFile;
  final VideoTransform transform;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoRotateState copyWith({
    VideoRotateStatus? status,
    File? inputFile,
    VideoTransform? transform,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoRotateState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        transform: transform ?? this.transform,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        transform,
        outputFile?.path,
        errorMessage,
      ];
}
