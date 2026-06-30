part of 'audio_merge_bloc.dart';

sealed class AudioMergeEvent extends Equatable {
  const AudioMergeEvent();
  @override
  List<Object?> get props => [];
}

final class AudioMergeFilesAdded extends AudioMergeEvent {
  const AudioMergeFilesAdded();
}

final class AudioMergeFileRemoved extends AudioMergeEvent {
  const AudioMergeFileRemoved(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

final class AudioMergeExecute extends AudioMergeEvent {
  const AudioMergeExecute();
}

final class AudioMergeReset extends AudioMergeEvent {
  const AudioMergeReset();
}
