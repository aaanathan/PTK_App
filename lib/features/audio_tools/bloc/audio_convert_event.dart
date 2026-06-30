part of 'audio_convert_bloc.dart';

sealed class AudioConvertEvent extends Equatable {
  const AudioConvertEvent();
  @override
  List<Object?> get props => [];
}

final class AudioConvertFilePicked extends AudioConvertEvent {
  const AudioConvertFilePicked();
}

final class AudioConvertFormatChanged extends AudioConvertEvent {
  const AudioConvertFormatChanged(this.format);
  final String format;
  @override
  List<Object?> get props => [format];
}

final class AudioConvertExecute extends AudioConvertEvent {
  const AudioConvertExecute();
}

final class AudioConvertReset extends AudioConvertEvent {
  const AudioConvertReset();
}
