part of 'image_to_pdf_bloc.dart';

enum ImageToPdfStatus { idle, loading, processing, success, failure }

final class ImageToPdfState extends Equatable {
  const ImageToPdfState({
    this.status = ImageToPdfStatus.idle,
    this.inputFiles = const [],
    this.outputFile,
    this.errorMessage,
  });

  final ImageToPdfStatus status;
  final List<File> inputFiles;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFiles.isNotEmpty;
  bool get canExecute => hasInput;

  ImageToPdfState copyWith({
    ImageToPdfStatus? status,
    List<File>? inputFiles,
    File? outputFile,
    String? errorMessage,
  }) =>
      ImageToPdfState(
        status: status ?? this.status,
        inputFiles: inputFiles ?? this.inputFiles,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFiles.map((f) => f.path).toList(),
        outputFile?.path,
        errorMessage,
      ];
}
