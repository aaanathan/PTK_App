part of 'audio_extract_bloc.dart';

enum AudioExtractStatus { idle, loading, processing, success, failure }

final class AudioExtractState extends Equatable {
  const AudioExtractState({
    this.status = AudioExtractStatus.idle,
    this.inputFile,
    this.targetFormat = 'mp3',
    this.outputFile,
    this.errorMessage,
  });

  final AudioExtractStatus status;
  final File? inputFile;
  final String targetFormat;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  static const supportedFormats = ['mp3', 'aac', 'wav'];

  AudioExtractState copyWith({
    AudioExtractStatus? status,
    File? inputFile,
    String? targetFormat,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioExtractState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        targetFormat: targetFormat ?? this.targetFormat,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        targetFormat,
        outputFile?.path,
        errorMessage,
      ];
}
