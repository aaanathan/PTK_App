part of 'audio_merge_bloc.dart';

enum AudioMergeStatus { idle, processing, success, failure }

final class AudioMergeState extends Equatable {
  const AudioMergeState({
    this.status = AudioMergeStatus.idle,
    this.inputFiles = const [],
    this.outputFile,
    this.errorMessage,
  });

  final AudioMergeStatus status;
  final List<File> inputFiles;
  final File? outputFile;
  final String? errorMessage;

  bool get canExecute => inputFiles.length >= 2;

  AudioMergeState copyWith({
    AudioMergeStatus? status,
    List<File>? inputFiles,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioMergeState(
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
