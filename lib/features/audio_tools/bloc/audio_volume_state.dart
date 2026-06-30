part of 'audio_volume_bloc.dart';

enum AudioVolumeStatus { idle, loading, processing, success, failure }

final class AudioVolumeState extends Equatable {
  const AudioVolumeState({
    this.status = AudioVolumeStatus.idle,
    this.inputFile,
    this.volumeMultiplier = 1.5,
    this.outputFile,
    this.errorMessage,
  });

  final AudioVolumeStatus status;
  final File? inputFile;
  final double volumeMultiplier;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  AudioVolumeState copyWith({
    AudioVolumeStatus? status,
    File? inputFile,
    double? volumeMultiplier,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioVolumeState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        volumeMultiplier: volumeMultiplier ?? this.volumeMultiplier,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        volumeMultiplier,
        outputFile?.path,
        errorMessage,
      ];
}
