part of 'voice_recorder_bloc.dart';

enum VoiceRecorderStatus { idle, recording, success, failure }

final class VoiceRecorderState extends Equatable {
  const VoiceRecorderState({
    this.status = VoiceRecorderStatus.idle,
    this.outputFile,
    this.durationSeconds = 0,
    this.errorMessage,
  });

  final VoiceRecorderStatus status;
  final File? outputFile;
  final int durationSeconds;
  final String? errorMessage;

  String get formattedDuration {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  VoiceRecorderState copyWith({
    VoiceRecorderStatus? status,
    File? outputFile,
    int? durationSeconds,
    String? errorMessage,
  }) =>
      VoiceRecorderState(
        status: status ?? this.status,
        outputFile: outputFile ?? this.outputFile,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        outputFile?.path,
        durationSeconds,
        errorMessage,
      ];
}
