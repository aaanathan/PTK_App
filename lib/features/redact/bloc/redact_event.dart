part of 'redact_bloc.dart';

enum RedactMode { text, region }

sealed class RedactEvent {
  const RedactEvent();
}

final class RedactModeChanged extends RedactEvent {
  const RedactModeChanged(this.mode);
  final RedactMode mode;
}

final class RedactSearchTextChanged extends RedactEvent {
  const RedactSearchTextChanged(this.text);
  final String text;
}

final class RedactRegionAdded extends RedactEvent {
  const RedactRegionAdded(this.region);
  final RedactionRegion region;
}

final class RedactRegionRemoved extends RedactEvent {
  const RedactRegionRemoved(this.index);
  final int index;
}

final class RedactPageChanged extends RedactEvent {
  const RedactPageChanged(this.pageNumber);
  final int pageNumber;
}

final class RedactExecute extends RedactEvent {
  const RedactExecute();
}

final class RedactReset extends RedactEvent {
  const RedactReset();
}
