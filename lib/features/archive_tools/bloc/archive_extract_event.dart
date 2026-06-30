part of 'archive_extract_bloc.dart';

sealed class ArchiveExtractEvent extends Equatable {
  const ArchiveExtractEvent();
  @override
  List<Object?> get props => [];
}

final class ArchiveExtractFilePicked extends ArchiveExtractEvent {
  const ArchiveExtractFilePicked();
}

final class ArchiveExtractExecute extends ArchiveExtractEvent {
  const ArchiveExtractExecute();
}

final class ArchiveExtractReset extends ArchiveExtractEvent {
  const ArchiveExtractReset();
}
