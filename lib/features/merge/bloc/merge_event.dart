part of 'merge_bloc.dart';

sealed class MergeEvent {
  const MergeEvent();
}

final class MergeAddDocuments extends MergeEvent {
  const MergeAddDocuments();
}

final class MergeRemoveDocument extends MergeEvent {
  const MergeRemoveDocument(this.index);
  final int index;
}

final class MergeReorderDocuments extends MergeEvent {
  const MergeReorderDocuments({required this.oldIndex, required this.newIndex});
  final int oldIndex;
  final int newIndex;
}

final class MergeExecute extends MergeEvent {
  const MergeExecute();
}

final class MergeReset extends MergeEvent {
  const MergeReset();
}
