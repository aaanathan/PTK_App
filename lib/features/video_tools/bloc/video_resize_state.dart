part of 'video_resize_bloc.dart';

enum VideoResizeStatus { idle, loading, processing, success, failure }

const kResizePresets = [
  '3840x2160',
  '1920x1080',
  '1280x720',
  '854x480',
  '640x360',
];

const kPresetLabels = {
  '3840x2160': '4K',
  '1920x1080': 'FHD',
  '1280x720': 'HD',
  '854x480': 'SD',
  '640x360': '360p',
};

final class VideoResizeState extends Equatable {
  const VideoResizeState({
    this.status = VideoResizeStatus.idle,
    this.inputFile,
    this.preset = '1280x720',
    this.outputFile,
    this.errorMessage,
  });

  final VideoResizeStatus status;
  final File? inputFile;
  final String preset;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoResizeState copyWith({
    VideoResizeStatus? status,
    File? inputFile,
    String? preset,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoResizeState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        preset: preset ?? this.preset,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        preset,
        outputFile?.path,
        errorMessage,
      ];
}
