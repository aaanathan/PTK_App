part of 'pdf_to_word_bloc.dart';

enum PdfToWordStatus { idle, processing, success, failure }

final class PdfToWordState extends Equatable {
  const PdfToWordState({
    required this.document,
    this.status = PdfToWordStatus.idle,
    this.outputFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final PdfToWordStatus status;
  final File? outputFile;
  final String? errorMessage;

  PdfToWordState copyWith({
    PdfToWordStatus? status,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfToWordState(
        document: document,
        status: status ?? this.status,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [document, status, outputFile, errorMessage];
}
