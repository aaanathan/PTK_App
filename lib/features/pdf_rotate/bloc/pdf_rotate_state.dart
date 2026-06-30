part of 'pdf_rotate_bloc.dart';

enum PdfRotateStatus { idle, loading, processing, success, failure }

final class PdfRotateState extends Equatable {
  const PdfRotateState({
    this.status = PdfRotateStatus.idle,
    this.inputFile,
    this.pageCount = 0,
    this.selectedPages = const {},
    this.rotationAngle = 90,
    this.outputFile,
    this.errorMessage,
  });

  final PdfRotateStatus status;
  final File? inputFile;
  final int pageCount;
  final Set<int> selectedPages;
  final int rotationAngle; // 90, 180, 270
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput && selectedPages.isNotEmpty;

  PdfRotateState copyWith({
    PdfRotateStatus? status,
    File? inputFile,
    int? pageCount,
    Set<int>? selectedPages,
    int? rotationAngle,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfRotateState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        pageCount: pageCount ?? this.pageCount,
        selectedPages: selectedPages ?? this.selectedPages,
        rotationAngle: rotationAngle ?? this.rotationAngle,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        pageCount,
        selectedPages,
        rotationAngle,
        outputFile?.path,
        errorMessage,
      ];
}
