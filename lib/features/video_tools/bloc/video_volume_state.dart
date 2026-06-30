part of 'video_volume_bloc.dart';

enum VideoVolumeStatus { idle, loading, processing, success, failure }

final class VideoVolumeState extends Equatable {
  const VideoVolumeState({
    this.status = VideoVolumeStatus.idle,
    this.inputFile,
    this.volume = 1.5,
    this.muted = false,
    this.outputFile,
    this.errorMessage,
  });

  final VideoVolumeStatus status;
  final File? inputFile;
  final double volume;
  final bool muted;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoVolumeState copyWith({
    VideoVolumeStatus? status,
    File? inputFile,
    double? volume,
    bool? muted,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoVolumeState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        volume: volume ?? this.volume,
        muted: muted ?? this.muted,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        volume,
        muted,
        outputFile?.path,
        errorMessage,
      ];
}
