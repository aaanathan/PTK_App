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

final class VideoMergeReset extends VideoMergeEvent {
  const VideoMergeReset();
}
