import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ptk_app/core/domain/entities/compression_level.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/pdf_engine.dart';
import 'package:ptk_app/features/compress/bloc/compress_bloc.dart';
import 'package:uuid/uuid.dart';

class MockPdfRepository extends Mock implements PdfRepository {}
class MockPdfEngine extends Mock implements PdfEngine {}
class MockFile extends Mock implements File {}
class MockDirectory extends Mock implements Directory {}

PdfDocument _fakeDoc() {
  final file = MockFile();
  when(() => file.path).thenReturn('/tmp/test.pdf');
  return PdfDocument(
    id: const Uuid().v4(),
    file: file,
    name: 'test.pdf',
    pageCount: 3,
    fileSizeBytes: 1024 * 500,
    createdAt: DateTime.now(),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(MockFile());
    registerFallbackValue(MockDirectory());
    registerFallbackValue(CompressionLevel.balanced);
    registerFallbackValue(_fakeDoc());
  });

  late MockPdfRepository repo;
  late MockPdfEngine engine;

  setUp(() {
    repo = MockPdfRepository();
    engine = MockPdfEngine();
  });

  CompressBloc makeBloc(PdfDocument doc) => CompressBloc(
        document: doc,
        repository: repo,
        engine: engine,
      );

  group('CompressBloc', () {
    test('initial state has balanced level', () {
      final bloc = makeBloc(_fakeDoc());
      expect(bloc.state.level, CompressionLevel.balanced);
      expect(bloc.state.status, CompressStatus.idle);
    });

    blocTest<CompressBloc, CompressState>(
      'CompressLevelChanged updates level',
      build: () => makeBloc(_fakeDoc()),
      act: (b) => b.add(const CompressLevelChanged(CompressionLevel.small)),
      expect: () => [
        isA<CompressState>().having((s) => s.level, 'level', CompressionLevel.small),
      ],
    );

    blocTest<CompressBloc, CompressState>(
      'CompressExecute emits processing then success',
      setUp: () {
        final fakeDir = MockDirectory();
        when(() => fakeDir.path).thenReturn('/tmp');
        when(() => repo.getTempDirectory()).thenAnswer((_) async => fakeDir);

        final fakeOutput = MockFile();
        when(fakeOutput.lengthSync).thenReturn(200 * 1024);
        when(() => engine.compress(any(), any(), any()))
            .thenAnswer((_) async => PdfOperationSuccess(fakeOutput));
      },
      build: () => makeBloc(_fakeDoc()),
      act: (b) => b.add(const CompressExecute()),
      expect: () => [
        isA<CompressState>().having((s) => s.status, 'status', CompressStatus.processing),
        isA<CompressState>()
            .having((s) => s.status, 'status', CompressStatus.success)
            .having((s) => s.outputFile, 'outputFile', isNotNull),
      ],
    );

    blocTest<CompressBloc, CompressState>(
      'CompressExecute emits failure on engine error',
      setUp: () {
        final fakeDir = MockDirectory();
        when(() => fakeDir.path).thenReturn('/tmp');
        when(() => repo.getTempDirectory()).thenAnswer((_) async => fakeDir);
        when(() => engine.compress(any(), any(), any()))
            .thenAnswer((_) async => const PdfOperationFailure('disk full'));
      },
      build: () => makeBloc(_fakeDoc()),
      act: (b) => b.add(const CompressExecute()),
      expect: () => [
        isA<CompressState>().having((s) => s.status, 'status', CompressStatus.processing),
        isA<CompressState>()
            .having((s) => s.status, 'status', CompressStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'disk full'),
      ],
    );

    blocTest<CompressBloc, CompressState>(
      'CompressReset restores initial state',
      setUp: () {
        final fakeDir = MockDirectory();
        when(() => fakeDir.path).thenReturn('/tmp');
        when(() => repo.getTempDirectory()).thenAnswer((_) async => fakeDir);
        when(() => engine.compress(any(), any(), any()))
            .thenAnswer((_) async => const PdfOperationFailure('err'));
      },
      build: () => makeBloc(_fakeDoc()),
      act: (b) async {
        b.add(const CompressExecute());
        await Future<void>.delayed(Duration.zero);
        b.add(const CompressReset());
      },
      expect: () => [
        isA<CompressState>().having((s) => s.status, 'status', CompressStatus.processing),
        isA<CompressState>().having((s) => s.status, 'status', CompressStatus.failure),
        isA<CompressState>().having((s) => s.status, 'status', CompressStatus.idle),
      ],
    );
  });
}
