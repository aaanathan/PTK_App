part of 'split_bloc.dart';

enum SplitMode { byRange, everyN, extractPages }

sealed class SplitEvent {
  const SplitEvent();
}

final class SplitModeChanged extends SplitEvent {
  const SplitModeChanged(this.mode);
  final SplitMode mode;
}

final class SplitRangesUpdated extends SplitEvent {
  const SplitRangesUpdated(this.rangesText);
  final String rangesText;
}

final class SplitEveryNUpdated extends SplitEvent {
  const SplitEveryNUpdated(this.n);
  final int n;
}

final class SplitPagesSelectionChanged extends SplitEvent {
  const SplitPagesSelectionChanged(this.selectedPages);
  final Set<int> selectedPages;
}

final class SplitExecute extends SplitEvent {
  const SplitExecute();
}

final class SplitReset extends SplitEvent {
  const SplitReset();
}
