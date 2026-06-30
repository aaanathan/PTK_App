part of 'pdf_page_numbers_bloc.dart';

enum PdfPageNumbersStatus { idle, loading, processing, success, failure }

final class PdfPageNumbersState extends Equatable {
  const PdfPageNumbersState({
    this.status = PdfPageNumbersStatus.idle,
    this.inputFile,
    this.position = PageNumberPosition.bottomCenter,
    this.fontSize = 10.0,
    this.outputFile,
    this.errorMessage,
  });

  final PdfPageNumbersStatus status;
  final File? inputFile;
  final PageNumberPosition position;
  final double fontSize;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  PdfPageNumbersState copyWith({
    PdfPageNumbersStatus? status,
    File? inputFile,
    PageNumberPosition? position,
    double? fontSize,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfPageNumbersState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        position: position ?? this.position,
        fontSize: fontSize ?? this.fontSize,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, inputFile?.path, position, fontSize, outputFile?.path, errorMessage];
}
