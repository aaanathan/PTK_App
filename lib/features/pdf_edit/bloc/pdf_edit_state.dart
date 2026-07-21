part of 'pdf_edit_bloc.dart';

enum PdfEditMode { draw, text, replaceText }

enum PdfEditStatus { idle, processing, success, failure }

enum PdfEditHistoryAction { stroke, text, replacement }

class PdfEditState extends Equatable {
  const PdfEditState({
    required this.document,
    this.currentPage = 1,
    this.mode = PdfEditMode.draw,
    this.selectedColorARGB = 0xFF000000,
    this.strokeWidth = 4.0,
    this.strokes = const [],
    this.texts = const [],
    this.replacements = const [],
    this.history = const [],
    this.status = PdfEditStatus.idle,
    this.outputFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final int currentPage;
  final PdfEditMode mode;
  final int selectedColorARGB;
  final double strokeWidth;
  final List<PdfAnnotationStroke> strokes;
  final List<PdfAnnotationText> texts;
  final List<PdfTextReplacement> replacements;
  final List<PdfEditHistoryAction> history;
  final PdfEditStatus status;
  final File? outputFile;
  final String? errorMessage;

  bool get hasEdits => strokes.isNotEmpty || texts.isNotEmpty || replacements.isNotEmpty;

  PdfEditState copyWith({
    int? currentPage,
    PdfEditMode? mode,
    int? selectedColorARGB,
    double? strokeWidth,
    List<PdfAnnotationStroke>? strokes,
    List<PdfAnnotationText>? texts,
    List<PdfTextReplacement>? replacements,
    List<PdfEditHistoryAction>? history,
    PdfEditStatus? status,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfEditState(
        document: document,
        currentPage: currentPage ?? this.currentPage,
        mode: mode ?? this.mode,
        selectedColorARGB: selectedColorARGB ?? this.selectedColorARGB,
        strokeWidth: strokeWidth ?? this.strokeWidth,
        strokes: strokes ?? this.strokes,
        texts: texts ?? this.texts,
        replacements: replacements ?? this.replacements,
        history: history ?? this.history,
        status: status ?? this.status,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        document,
        currentPage,
        mode,
        selectedColorARGB,
        strokeWidth,
        strokes,
        texts,
        replacements,
        history,
        status,
        outputFile,
        errorMessage,
      ];
}
