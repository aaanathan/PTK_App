part of 'merge_bloc.dart';

enum MergeStatus { idle, loading, processing, success, failure }

final class MergeState extends Equatable {
  const MergeState({
    this.status = MergeStatus.idle,
    this.documents = const [],
    this.outputFile,
    this.errorMessage,
  });

  final MergeStatus status;
  final List<PdfDocument> documents;
  final File? outputFile;
  final String? errorMessage;

  int get totalPageCount => documents.fold(0, (sum, d) => sum + d.pageCount);

  MergeState copyWith({
    MergeStatus? status,
    List<PdfDocument>? documents,
    File? outputFile,
    String? errorMessage,
  }) {
    return MergeState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      outputFile: outputFile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, documents, outputFile, errorMessage];
}
