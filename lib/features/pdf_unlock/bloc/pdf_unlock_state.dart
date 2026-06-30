part of 'pdf_unlock_bloc.dart';

enum PdfUnlockStatus { idle, loading, processing, success, failure }

final class PdfUnlockState extends Equatable {
  const PdfUnlockState({
    this.status = PdfUnlockStatus.idle,
    this.inputFile,
    this.password = '',
    this.outputFile,
    this.errorMessage,
  });

  final PdfUnlockStatus status;
  final File? inputFile;
  final String password;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput && password.isNotEmpty;

  PdfUnlockState copyWith({
    PdfUnlockStatus? status,
    File? inputFile,
    String? password,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfUnlockState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        password: password ?? this.password,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, password, outputFile?.path, errorMessage];
}
