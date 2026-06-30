part of 'compress_bloc.dart';

enum CompressStatus { idle, processing, success, previewSuccess, failure }

final class CompressState extends Equatable {
  const CompressState({
    required this.document,
    this.status = CompressStatus.idle,
    this.level = CompressionLevel.balanced,
    this.outputFile,
    this.outputSizeBytes,
    this.previewFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final CompressStatus status;
  final CompressionLevel level;
  final File? outputFile;
  final int? outputSizeBytes;
  final File? previewFile;
  final String? errorMessage;

  double get savingsPercent {
    if (outputSizeBytes == null || document.fileSizeBytes == 0) return 0;
    return (1 - outputSizeBytes! / document.fileSizeBytes) * 100;
  }

  CompressState copyWith({
    CompressStatus? status,
    CompressionLevel? level,
    File? outputFile,
    int? outputSizeBytes,
    File? previewFile,
    String? errorMessage,
  }) {
    return CompressState(
      document: document,
      status: status ?? this.status,
      level: level ?? this.level,
      outputFile: outputFile ?? this.outputFile,
      outputSizeBytes: outputSizeBytes ?? this.outputSizeBytes,
      previewFile: previewFile ?? this.previewFile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [document, status, level, outputFile, outputSizeBytes, previewFile, errorMessage];
}
