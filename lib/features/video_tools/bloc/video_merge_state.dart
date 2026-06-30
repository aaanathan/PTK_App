part of 'video_merge_bloc.dart';

enum VideoMergeStatus { idle, loading, processing, success, failure }

final class VideoMergeState extends Equatable {
  const VideoMergeState({
    this.status = VideoMergeStatus.idle,
    this.inputFiles = const [],
    this.outputFile,
    this.errorMessage,
  });

  final VideoMergeStatus status;
  final List<File> inputFiles;
  final File? outputFile;
  final String? errorMessage;

  bool get hasFiles => inputFiles.isNotEmpty;
  bool get canMerge => inputFiles.length >= 2;

  VideoMergeState copyWith({
    VideoMergeStatus? status,
    List<File>? inputFiles,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoMergeState(
        status: status ?? this.status,
        inputFiles: inputFiles ?? this.inputFiles,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFiles.map((f) => f.path).toList(),
        outputFile?.path,
        errorMessage,
      ];
}
