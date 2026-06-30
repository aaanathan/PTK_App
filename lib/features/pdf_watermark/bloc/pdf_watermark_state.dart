part of 'pdf_watermark_bloc.dart';

enum PdfWatermarkStatus { idle, loading, processing, success, failure }

final class PdfWatermarkState extends Equatable {
  const PdfWatermarkState({
    this.status = PdfWatermarkStatus.idle,
    this.inputFile,
    this.watermarkText = 'CONFIDENTIAL',
    this.opacity = 0.3,
    this.fontSize = 60.0,
    this.outputFile,
    this.errorMessage,
  });

  final PdfWatermarkStatus status;
  final File? inputFile;
  final String watermarkText;
  final double opacity;
  final double fontSize;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput && watermarkText.isNotEmpty;

  PdfWatermarkState copyWith({
    PdfWatermarkStatus? status,
    File? inputFile,
    String? watermarkText,
    double? opacity,
    double? fontSize,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfWatermarkState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        watermarkText: watermarkText ?? this.watermarkText,
        opacity: opacity ?? this.opacity,
        fontSize: fontSize ?? this.fontSize,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        watermarkText,
        opacity,
        fontSize,
        outputFile?.path,
        errorMessage,
      ];
}
