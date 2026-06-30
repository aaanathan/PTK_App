part of 'reorder_bloc.dart';

enum ReorderStatus { idle, processing, success, failure }

final class ReorderState extends Equatable {
  const ReorderState({
    required this.document,
    required this.pageOrder,
    this.status = ReorderStatus.idle,
    this.pendingRotations = const {},
    this.outputFile,
    this.errorMessage,
  });

  final PdfDocument document;
  final List<int> pageOrder;
  final ReorderStatus status;
  // Map of original page number → cumulative rotation degrees
  final Map<int, int> pendingRotations;
  final File? outputFile;
  final String? errorMessage;

  bool get isModified {
    if (pageOrder.length != document.pageCount) return true;
    if (pendingRotations.values.any((r) => r != 0)) return true;
    for (var i = 0; i < pageOrder.length; i++) {
      if (pageOrder[i] != i + 1) return true;
    }
    return false;
  }

  ReorderState copyWith({
    List<int>? pageOrder,
    ReorderStatus? status,
    Map<int, int>? pendingRotations,
    File? outputFile,
    String? errorMessage,
  }) {
    return ReorderState(
      document: document,
      pageOrder: pageOrder ?? this.pageOrder,
      status: status ?? this.status,
      pendingRotations: pendingRotations ?? this.pendingRotations,
      outputFile: outputFile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [document, pageOrder, status, pendingRotations, outputFile, errorMessage];
}
