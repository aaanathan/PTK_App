part of 'pdf_to_image_bloc.dart';

enum PdfToImageStatus { idle, loading, processing, success, failure }

final class PdfToImageState extends Equatable {
  const PdfToImageState({
    this.status = PdfToImageStatus.idle,
    this.inputFile,
    this.format = 'jpg',
    this.dpi = 150,
    this.outputFiles = const [],
    this.pageCount = 0,
    this.errorMessage,
  });

  final PdfToImageStatus status;
  final File? inputFile;
  final String format;
  final int dpi;
  final List<File> outputFiles;
  final int pageCount;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput;

  PdfToImageState copyWith({
    PdfToImageStatus? status,
    File? inputFile,
    String? format,
    int? dpi,
    List<File>? outputFiles,
    int? pageCount,
    String? errorMessage,
  }) =>
      PdfToImageState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        format: format ?? this.format,
        dpi: dpi ?? this.dpi,
        outputFiles: outputFiles ?? this.outputFiles,
        pageCount: pageCount ?? this.pageCount,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        format,
        dpi,
        outputFiles.map((f) => f.path).toList(),
        pageCount,
        errorMessage,
      ];
}
