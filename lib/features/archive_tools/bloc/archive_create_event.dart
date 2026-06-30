part of 'archive_create_bloc.dart';

sealed class ArchiveCreateEvent extends Equatable {
  const ArchiveCreateEvent();
  @override
  List<Object?> get props => [];
}

final class ArchiveCreateFilesAdded extends ArchiveCreateEvent {
  const ArchiveCreateFilesAdded();
}

final class ArchiveCreateFileRemoved extends ArchiveCreateEvent {
  const ArchiveCreateFileRemoved(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

final class ArchiveCreateArchiveNameChanged extends ArchiveCreateEvent {
  const ArchiveCreateArchiveNameChanged(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

final class ArchiveCreateExecute extends ArchiveCreateEvent {
  const ArchiveCreateExecute();
}

final class ArchiveCreateReset extends ArchiveCreateEvent {
  const ArchiveCreateReset();
}
