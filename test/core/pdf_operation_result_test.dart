import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';

void main() {
  group('PdfOperationResult sealed class', () {
    test('PdfOperationSuccess holds value', () {
      const result = PdfOperationSuccess('output.pdf');
      expect(result.value, 'output.pdf');
    });

    test('PdfOperationFailure holds message and optional cause', () {
      final cause = Exception('disk full');
      final result = PdfOperationFailure<String>('Write failed', cause: cause);
      expect(result.message, 'Write failed');
      expect(result.cause, cause);
    });

    test('PdfOperationFailure without cause has null cause', () {
      const result = PdfOperationFailure<int>('Bad input');
      expect(result.cause, isNull);
    });

    test('switch exhaustively matches both cases', () {
      const PdfOperationResult<String> result = PdfOperationSuccess('ok');
      final label = switch (result) {
        PdfOperationSuccess() => 'success',
        PdfOperationFailure() => 'failure',
      };
      expect(label, 'success');
    });
  });
}
