part of 'compress_bloc.dart';

sealed class CompressEvent {
  const CompressEvent();
}

final class CompressLevelChanged extends CompressEvent {
  const CompressLevelChanged(this.level);
  final CompressionLevel level;
}

final class CompressExecute extends CompressEvent {
  const CompressExecute();
}

final class CompressPreviewExecute extends CompressEvent {
  const CompressPreviewExecute();
}

final class CompressReset extends CompressEvent {
  const CompressReset();
}
