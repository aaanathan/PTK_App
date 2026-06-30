part of 'archive_extract_bloc.dart';

enum ArchiveExtractStatus { idle, loading, processing, success, failure }

final class ArchiveExtractState extends Equatable {
  const ArchiveExtractState({
    this.status = ArchiveExtractStatus.idle,
    this.inputFile,
    this.contents = const [],
    this.outputFiles = const [],
    this.outputDirectory,
    this.errorMessage,
  });

  final ArchiveExtractStatus status;
  final File? inputFile;
  final List<String> contents;
  final List<File> outputFiles;
  final String? outputDirectory;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  ArchiveExtractState copyWith({
    ArchiveExtractStatus? status,
    File? inputFile,
    List<String>? contents,
    List<File>? outputFiles,
    String? outputDirectory,
    String? errorMessage,
  }) =>
      ArchiveExtractState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        contents: contents ?? this.contents,
        outputFiles: outputFiles ?? this.outputFiles,
        outputDirectory: outputDirectory ?? this.outputDirectory,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        contents,
        outputFiles.map((f) => f.path).toList(),
        outputDirectory,
        errorMessage,
      ];
}
