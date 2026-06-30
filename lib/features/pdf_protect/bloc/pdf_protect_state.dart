part of 'pdf_protect_bloc.dart';

enum PdfProtectStatus { idle, loading, processing, success, failure }

final class PdfProtectState extends Equatable {
  const PdfProtectState({
    this.status = PdfProtectStatus.idle,
    this.inputFile,
    this.password = '',
    this.outputFile,
    this.errorMessage,
  });

  final PdfProtectStatus status;
  final File? inputFile;
  final String password;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get canExecute => hasInput && password.length >= 4;

  PdfProtectState copyWith({
    PdfProtectStatus? status,
    File? inputFile,
    String? password,
    File? outputFile,
    String? errorMessage,
  }) =>
      PdfProtectState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        password: password ?? this.password,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, password, outputFile?.path, errorMessage];
}
