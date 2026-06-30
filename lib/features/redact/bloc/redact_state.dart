part of 'redact_bloc.dart';

enum RedactStatus { idle, processing, success, failure }

final class RedactState extends Equatable {
  const RedactState({
    required this.document,
    this.status = RedactStatus.idle,
    this.mode = RedactMode.text,
    this.searchText = '',
    this.regions = const [],
    this.currentPage = 1,
    this.outputFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final RedactStatus status;
  final RedactMode mode;
  final String searchText;
  final List<RedactionRegion> regions;
  final int currentPage;
  final File? outputFile;
  final String? errorMessage;

  RedactState copyWith({
    RedactStatus? status,
    RedactMode? mode,
    String? searchText,
    List<RedactionRegion>? regions,
    int? currentPage,
    File? outputFile,
    String? errorMessage,
  }) {
    return RedactState(
      document: document,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      searchText: searchText ?? this.searchText,
      regions: regions ?? this.regions,
      currentPage: currentPage ?? this.currentPage,
      outputFile: outputFile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [document, status, mode, searchText, regions, currentPage, outputFile, errorMessage];
}
