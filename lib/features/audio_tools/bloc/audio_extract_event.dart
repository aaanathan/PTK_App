part of 'audio_extract_bloc.dart';

sealed class AudioExtractEvent extends Equatable {
  const AudioExtractEvent();
  @override
  List<Object?> get props => [];
}

final class AudioExtractFilePicked extends AudioExtractEvent {
  const AudioExtractFilePicked();
}

final class AudioExtractFormatChanged extends AudioExtractEvent {
  const AudioExtractFormatChanged(this.format);
  final String format;
  @override
  List<Object?> get props => [format];
}

final class AudioExtractExecute extends AudioExtractEvent {
  const AudioExtractExecute();
}

final class AudioExtractReset extends AudioExtractEvent {
  const AudioExtractReset();
}
