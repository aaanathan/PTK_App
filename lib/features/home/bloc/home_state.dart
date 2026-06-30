part of 'home_bloc.dart';

enum HomeStatus { initial, loading, success, failure }

final class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.recentDocuments = const [],
    this.errorMessage,
    this.openedDocument,
    this.pendingTool,
  });

  final HomeStatus status;
  final List<PdfDocument> recentDocuments;
  final String? errorMessage;
  final PdfDocument? openedDocument;
  // Opaque pending tool forwarded from HomeFilePicked.
  final Object? pendingTool;

  HomeState copyWith({
    HomeStatus? status,
    List<PdfDocument>? recentDocuments,
    String? errorMessage,
    PdfDocument? openedDocument,
    Object? pendingTool,
  }) {
    return HomeState(
      status: status ?? this.status,
      recentDocuments: recentDocuments ?? this.recentDocuments,
      errorMessage: errorMessage,
      openedDocument: openedDocument,
      pendingTool: pendingTool,
    );
  }

  @override
  List<Object?> get props =>
      [status, recentDocuments, errorMessage, openedDocument, pendingTool];
}
