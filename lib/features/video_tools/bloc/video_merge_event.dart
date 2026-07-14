part of 'video_merge_bloc.dart';

sealed class VideoMergeEvent extends Equatable {
  const VideoMergeEvent();
  @override
  List<Object?> get props => [];
}

final class VideoMergeFilesAdded extends VideoMergeEvent {
  const VideoMergeFilesAdded();
}

final class VideoMergeFileRemoved extends VideoMergeEvent {
  const VideoMergeFileRemoved(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

final class VideoMergeExecute extends VideoMergeEvent {
  const VideoMergeExecute();
}

final class VideoMergeReorder extends VideoMergeEvent {
  const VideoMergeReorder(this.oldIndex, this.newIndex);
  final int oldIndex;
  final int newIndex;
  @override
  List<Object?> get props => [oldIndex, newIndex];
}

final class VideoMergeDurationChanged extends VideoMergeEvent {
  const VideoMergeDurationChanged({
    required this.index,
    required this.startTime,
    this.endTime,
  });
  final int index;
  final Duration startTime;
  final Duration? endTime;
  @override
  List<Object?> get props => [index, startTime, endTime];
}

final class VideoMergeReset extends VideoMergeEvent {
  const VideoMergeReset();
}

final class VideoMergeTransitionTypeChanged extends VideoMergeEvent {
  const VideoMergeTransitionTypeChanged(this.transitionType);
  final String transitionType;
  @override
  List<Object?> get props => [transitionType];
}

final class VideoMergeTransitionDurationChanged extends VideoMergeEvent {
  const VideoMergeTransitionDurationChanged(this.transitionDuration);
  final double transitionDuration;
  @override
  List<Object?> get props => [transitionDuration];
}
