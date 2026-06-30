part of 'pdf_to_md_bloc.dart';

enum PdfToMdStatus { idle, processing, success, failure }

final class PdfToMdState extends Equatable {
  const PdfToMdState({
    required this.document,
    this.status = PdfToMdStatus.idle,
    this.outputFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final PdfToMdStatus status;
  final File? outputFile;
  final String? errorMessage;

  PdfToMdState copyWith({
    PdfToMdStatus? status,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfToMdState(
        document: document,
        status: status ?? this.status,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [document, status, outputFile, errorMessage];
}
