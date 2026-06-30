part of 'archive_create_bloc.dart';

enum ArchiveCreateStatus { idle, processing, success, failure }

final class ArchiveCreateState extends Equatable {
  const ArchiveCreateState({
    this.status = ArchiveCreateStatus.idle,
    this.inputFiles = const [],
    this.archiveName = '',
    this.outputFile,
    this.errorMessage,
  });

  final ArchiveCreateStatus status;
  final List<File> inputFiles;
  final String archiveName;
  final File? outputFile;
  final String? errorMessage;

  bool get canExecute => inputFiles.isNotEmpty;

  ArchiveCreateState copyWith({
    ArchiveCreateStatus? status,
    List<File>? inputFiles,
    String? archiveName,
    File? outputFile,
    String? errorMessage,
  }) =>
      ArchiveCreateState(
        status: status ?? this.status,
        inputFiles: inputFiles ?? this.inputFiles,
        archiveName: archiveName ?? this.archiveName,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFiles.map((f) => f.path).toList(),
        archiveName,
        outputFile?.path,
        errorMessage,
      ];
}
