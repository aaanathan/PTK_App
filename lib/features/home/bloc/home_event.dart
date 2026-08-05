part of 'home_bloc.dart';

// Imported here so HomeScreen can reference _Tool via HomeFilePicked.
// _Tool is defined in home_screen.dart — we use Object? to avoid circular deps.

sealed class HomeEvent {
  const HomeEvent();
}

final class HomeLoadRecent extends HomeEvent {
  const HomeLoadRecent();
}

final class HomeFilePicked extends HomeEvent {
  const HomeFilePicked({this.pendingTool});
  // Opaque: the home screen casts this back to _Tool.
  final Object? pendingTool;
}

final class HomeRemoveRecent extends HomeEvent {
  const HomeRemoveRecent(this.documentId);
  final String documentId;
}

final class HomeClearOpenedDocument extends HomeEvent {
  const HomeClearOpenedDocument();
}

final class HomeFileLoaded extends HomeEvent {
  const HomeFileLoaded(this.document, {this.pendingTool});
  final PdfDocument document;
  final Object? pendingTool;
}
