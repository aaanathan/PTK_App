import 'dart:io';

sealed class PdfOperationResult<T> {
  const PdfOperationResult();
}

final class PdfOperationSuccess<T> extends PdfOperationResult<T> {
  const PdfOperationSuccess(this.value);
  final T value;
}

final class PdfOperationFailure<T> extends PdfOperationResult<T> {
  const PdfOperationFailure(this.message, {this.cause});
  final String message;
  final Object? cause;
}

typedef SingleFileResult = PdfOperationResult<File>;
typedef MultiFileResult = PdfOperationResult<List<File>>;
