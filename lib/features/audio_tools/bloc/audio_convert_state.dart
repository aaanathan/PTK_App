part of 'audio_convert_bloc.dart';

enum AudioConvertStatus { idle, loading, processing, success, failure }

final class AudioConvertState extends Equatable {
  const AudioConvertState({
    this.status = AudioConvertStatus.idle,
    this.inputFile,
    this.targetFormat = 'mp3',
    this.outputFile,
    this.errorMessage,
  });

  final AudioConvertStatus status;
  final File? inputFile;
  final String targetFormat;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  static const supportedFormats = ['mp3', 'wav', 'aac', 'flac', 'ogg', 'm4a'];

  AudioConvertState copyWith({
    AudioConvertStatus? status,
    File? inputFile,
    String? targetFormat,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioConvertState(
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
