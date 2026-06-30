part of 'split_bloc.dart';

enum SplitStatus { idle, processing, success, failure }

final class SplitState extends Equatable {
  const SplitState({
    required this.document,
    this.status = SplitStatus.idle,
    this.mode = SplitMode.byRange,
    this.rangesText = '',
    this.everyN = 1,
    this.selectedPages = const {},
    this.outputFiles = const [],
    this.errorMessage,
  });

  final PdfDocument document;
  final SplitStatus status;
  final SplitMode mode;
  final String rangesText;
  final int everyN;
  final Set<int> selectedPages;
  final List<File> outputFiles;
  final String? errorMessage;

  SplitState copyWith({
    SplitStatus? status,
    SplitMode? mode,
    String? rangesText,
    int? everyN,
    Set<int>? selectedPages,
    List<File>? outputFiles,
    String? errorMessage,
  }) {
    return SplitState(
      document: document,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      rangesText: rangesText ?? this.rangesText,
      everyN: everyN ?? this.everyN,
      selectedPages: selectedPages ?? this.selectedPages,
      outputFiles: outputFiles ?? this.outputFiles,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [document, status, mode, rangesText, everyN, selectedPages, outputFiles, errorMessage];
}
