import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/features/home/bloc/home_bloc.dart';
import 'package:uuid/uuid.dart';

class MockPdfRepository extends Mock implements PdfRepository {}
class MockFile extends Mock implements File {}

PdfDocument _fakeDoc([String? name]) {
  final file = MockFile();
  when(() => file.path).thenReturn('/tmp/${name ?? 'doc.pdf'}');
  return PdfDocument(
    id: const Uuid().v4(),
    file: file,
    name: name ?? 'doc.pdf',
    pageCount: 2,
    fileSizeBytes: 10240,
    createdAt: DateTime.now(),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(MockFile());
    registerFallbackValue(_fakeDoc());
  });

  late MockPdfRepository repo;

  setUp(() => repo = MockPdfRepository());

  group('HomeBloc', () {
    test('initial state is empty', () {
      final bloc = HomeBloc(repository: repo);
      expect(bloc.state.status, HomeStatus.initial);
      expect(bloc.state.recentDocuments, isEmpty);
      expect(bloc.state.openedDocument, isNull);
    });

    blocTest<HomeBloc, HomeState>(
      'HomeLoadRecent emits loading then success with docs',
      setUp: () {
        final docs = [_fakeDoc('a.pdf'), _fakeDoc('b.pdf')];
        when(() => repo.getRecentDocuments()).thenAnswer((_) async => docs);
      },
      build: () => HomeBloc(repository: repo),
      act: (b) => b.add(const HomeLoadRecent()),
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.success)
            .having((s) => s.recentDocuments.length, 'count', 2),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'HomeFilePicked on success sets openedDocument',
      setUp: () {
        final doc = _fakeDoc('picked.pdf');
        when(() => repo.pickAndOpen()).thenAnswer((_) async => PdfOperationSuccess(doc));
        when(() => repo.addToRecent(any())).thenAnswer((_) async {});
        when(() => repo.getRecentDocuments()).thenAnswer((_) async => [doc]);
      },
      build: () => HomeBloc(repository: repo),
      act: (b) => b.add(const HomeFilePicked()),
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.success)
            .having((s) => s.openedDocument?.name, 'name', 'picked.pdf'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'HomeFilePicked on failure emits failure with message',
      setUp: () {
        when(() => repo.pickAndOpen())
            .thenAnswer((_) async => const PdfOperationFailure('cancelled'));
      },
      build: () => HomeBloc(repository: repo),
      act: (b) => b.add(const HomeFilePicked()),
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'cancelled'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'HomeFilePicked stores pendingTool when provided',
      setUp: () {
        final doc = _fakeDoc();
        when(() => repo.pickAndOpen()).thenAnswer((_) async => PdfOperationSuccess(doc));
        when(() => repo.addToRecent(any())).thenAnswer((_) async {});
        when(() => repo.getRecentDocuments()).thenAnswer((_) async => [doc]);
      },
      build: () => HomeBloc(repository: repo),
      act: (b) => b.add(const HomeFilePicked(pendingTool: 'merge')),
      expect: () => [
        anything,
        isA<HomeState>().having((s) => s.pendingTool, 'pendingTool', 'merge'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'HomeRemoveRecent updates recent list',
      setUp: () {
        when(() => repo.removeFromRecent(any())).thenAnswer((_) async {});
        when(() => repo.getRecentDocuments()).thenAnswer((_) async => []);
      },
      build: () => HomeBloc(repository: repo),
      act: (b) => b.add(const HomeRemoveRecent('doc-id-1')),
      expect: () => [
        isA<HomeState>().having((s) => s.recentDocuments, 'docs', isEmpty),
      ],
    );
  });
}
