part of 'video_merge_bloc.dart';

enum VideoMergeStatus { idle, loading, processing, success, failure }

class VideoSegment extends Equatable {
  const VideoSegment({
    required this.file,
    this.duration,
    this.startTime = Duration.zero,
    this.endTime,
    this.hasAudio = true,
  });

  final File file;
  final Duration? duration;
  final Duration startTime;
  final Duration? endTime;
  final bool hasAudio;

  Duration get effectiveEndTime => endTime ?? duration ?? Duration.zero;

  VideoSegment copyWith({
    File? file,
    Duration? duration,
    Duration? startTime,
    Duration? endTime,
    bool? hasAudio,
    bool clearEndTime = false,
  }) {
    return VideoSegment(
      file: file ?? this.file,
      duration: duration ?? this.duration,
      startTime: startTime ?? this.startTime,
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
      hasAudio: hasAudio ?? this.hasAudio,
    );
  }

  @override
  List<Object?> get props => [file.path, duration, startTime, endTime, hasAudio];
}

final class VideoMergeState extends Equatable {
  const VideoMergeState({
    this.status = VideoMergeStatus.idle,
    this.inputFiles = const [],
    this.outputFile,
    this.errorMessage,
    this.transitionType = 'none',
    this.transitionDuration = 1.0,
  });

  final VideoMergeStatus status;
  final List<VideoSegment> inputFiles;
  final File? outputFile;
  final String? errorMessage;
  final String transitionType;
  final double transitionDuration;

  bool get hasFiles => inputFiles.isNotEmpty;
  bool get canMerge => inputFiles.length >= 2;

  double get shortestSegmentDuration {
    if (inputFiles.isEmpty) return 0.0;
    double minDur = double.infinity;
    for (final seg in inputFiles) {
      final dur = (seg.effectiveEndTime - seg.startTime).inMilliseconds / 1000.0;
      if (dur < minDur) {
        minDur = dur;
      }
    }
    return minDur == double.infinity ? 0.0 : minDur;
  }

  bool get isTransitionDurationValid {
    if (transitionType == 'none') return true;
    return transitionDuration < shortestSegmentDuration;
  }

  VideoMergeState copyWith({
    VideoMergeStatus? status,
    List<VideoSegment>? inputFiles,
    File? outputFile,
    String? errorMessage,
    String? transitionType,
    double? transitionDuration,
  }) =>
      VideoMergeState(
        status: status ?? this.status,
        inputFiles: inputFiles ?? this.inputFiles,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
        transitionType: transitionType ?? this.transitionType,
        transitionDuration: transitionDuration ?? this.transitionDuration,
      );

  @override
  List<Object?> get props => [
        status,
        inputFiles,
        outputFile?.path,
        errorMessage,
        transitionType,
        transitionDuration,
      ];
}
