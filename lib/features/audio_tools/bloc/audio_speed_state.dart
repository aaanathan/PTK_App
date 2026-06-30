part of 'audio_speed_bloc.dart';

enum AudioSpeedStatus { idle, loading, processing, success, failure }

final class AudioSpeedState extends Equatable {
  const AudioSpeedState({
    this.status = AudioSpeedStatus.idle,
    this.inputFile,
    this.speed = 1.5,
    this.outputFile,
    this.errorMessage,
  });

  final AudioSpeedStatus status;
  final File? inputFile;
  final double speed;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  AudioSpeedState copyWith({
    AudioSpeedStatus? status,
    File? inputFile,
    double? speed,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioSpeedState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        speed: speed ?? this.speed,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        speed,
        outputFile?.path,
        errorMessage,
      ];
}
