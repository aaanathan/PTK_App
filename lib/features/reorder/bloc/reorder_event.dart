part of 'reorder_bloc.dart';

sealed class ReorderEvent {
  const ReorderEvent();
}

final class ReorderPagesReordered extends ReorderEvent {
  const ReorderPagesReordered({required this.oldIndex, required this.newIndex});
  final int oldIndex;
  final int newIndex;
}

final class ReorderPagesDeleted extends ReorderEvent {
  const ReorderPagesDeleted(this.index);
  final int index;
}

final class ReorderPagesRotated extends ReorderEvent {
  const ReorderPagesRotated(this.index);
  final int index;
}

final class ReorderExecute extends ReorderEvent {
  const ReorderExecute();
}

final class ReorderReset extends ReorderEvent {
  const ReorderReset();
}
