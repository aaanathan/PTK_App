import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/features/qrcode_tools/bloc/qrcode_bloc.dart';

class MockPdfRepository extends Mock implements PdfRepository {}
class MockDirectory extends Mock implements Directory {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPdfRepository repo;
  late MockDirectory fakeDir;

  setUpAll(() {
    registerFallbackValue(MockDirectory());
  });

  setUp(() {
    repo = MockPdfRepository();
    fakeDir = MockDirectory();
    when(() => fakeDir.path).thenReturn(Directory.systemTemp.path);
    when(() => repo.getTempDirectory()).thenAnswer((_) async => fakeDir);
  });

  QrCodeBloc makeBloc() => QrCodeBloc(repository: repo);

  group('QrCodeBloc', () {
    test('initial state values are correct', () {
      final bloc = makeBloc();
      expect(bloc.state.qrText, '');
      expect(bloc.state.qrFgColor, 0xFF6200EA);
      expect(bloc.state.qrBgColor, 0xFFFFFFFF);
      expect(bloc.state.qrErrorLevel, 'M');
      expect(bloc.state.qrSize, 512.0);
      expect(bloc.state.barcodeText, '');
      expect(bloc.state.status, QrCodeStatus.idle);
    });

    blocTest<QrCodeBloc, QrCodeState>(
      'QrTextChanged updates state qrText',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const QrTextChanged('Hello World')),
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrText, 'qrText', 'Hello World'),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'QrColorsChanged updates foreground and background colors',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const QrColorsChanged(fgColor: 0xFF000000, bgColor: 0xFFFFFFFF)),
      expect: () => [
        isA<QrCodeState>()
            .having((s) => s.qrFgColor, 'qrFgColor', 0xFF000000)
            .having((s) => s.qrBgColor, 'qrBgColor', 0xFFFFFFFF),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'QrErrorLevelChanged updates error level',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const QrErrorLevelChanged('H')),
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrErrorLevel, 'qrErrorLevel', 'H'),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'QrSizeChanged updates size',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const QrSizeChanged(1024)),
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrSize, 'qrSize', 1024.0),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'QrMarginChanged updates margin',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const QrMarginChanged(4.0)),
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrMargin, 'qrMargin', 4.0),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'BarcodeTextChanged updates state barcodeText',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const BarcodeTextChanged('123456')),
      expect: () => [
        isA<QrCodeState>().having((s) => s.barcodeText, 'barcodeText', '123456'),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'BarcodeColorsChanged updates barcode colors',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const BarcodeColorsChanged(fgColor: 0xFFFF0000, bgColor: 0xFF00FF00)),
      expect: () => [
        isA<QrCodeState>()
            .having((s) => s.barcodeFgColor, 'barcodeFgColor', 0xFFFF0000)
            .having((s) => s.barcodeBgColor, 'barcodeBgColor', 0xFF00FF00),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'BarcodeTypeChanged updates format type',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const BarcodeTypeChanged('EAN13')),
      expect: () => [
        isA<QrCodeState>().having((s) => s.barcodeType, 'barcodeType', 'EAN13'),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'BarcodeDimensionsChanged updates width and height',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const BarcodeDimensionsChanged(width: 800, height: 300)),
      expect: () => [
        isA<QrCodeState>()
            .having((s) => s.barcodeWidth, 'barcodeWidth', 800.0)
            .having((s) => s.barcodeHeight, 'barcodeHeight', 300.0),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'BarcodeShowTextToggled updates showText flag',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const BarcodeShowTextToggled(false)),
      expect: () => [
        isA<QrCodeState>().having((s) => s.barcodeShowText, 'barcodeShowText', false),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'GenerateQrCodeImage fails when text is empty',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const GenerateQrCodeImage()),
      expect: () => [
        isA<QrCodeState>()
            .having((s) => s.status, 'status', QrCodeStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', isNotEmpty),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'GenerateQrCodeImage succeeds when text is not empty',
      build: () => makeBloc(),
      act: (bloc) {
        bloc.add(const QrTextChanged('https://example.com'));
        bloc.add(const GenerateQrCodeImage());
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrText, 'qrText', 'https://example.com'),
        isA<QrCodeState>().having((s) => s.status, 'status', QrCodeStatus.loading),
        isA<QrCodeState>()
            .having((s) => s.status, 'status', QrCodeStatus.success)
            .having((s) => s.outputPath, 'outputPath', isNotEmpty),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'GenerateBarcodeImage fails when text is empty',
      build: () => makeBloc(),
      act: (bloc) => bloc.add(const GenerateBarcodeImage()),
      expect: () => [
        isA<QrCodeState>()
            .having((s) => s.status, 'status', QrCodeStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', isNotEmpty),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'GenerateBarcodeImage succeeds when text is not empty',
      build: () => makeBloc(),
      act: (bloc) {
        bloc.add(const BarcodeTextChanged('123456789'));
        bloc.add(const GenerateBarcodeImage());
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<QrCodeState>().having((s) => s.barcodeText, 'barcodeText', '123456789'),
        isA<QrCodeState>().having((s) => s.status, 'status', QrCodeStatus.loading),
        isA<QrCodeState>()
            .having((s) => s.status, 'status', QrCodeStatus.success)
            .having((s) => s.outputPath, 'outputPath', isNotEmpty),
      ],
    );

    blocTest<QrCodeBloc, QrCodeState>(
      'QrCodeReset restores initial state values',
      build: () => makeBloc(),
      act: (bloc) async {
        bloc.add(const QrTextChanged('Modify'));
        bloc.add(const QrCodeReset());
      },
      expect: () => [
        isA<QrCodeState>().having((s) => s.qrText, 'qrText', 'Modify'),
        isA<QrCodeState>().having((s) => s.qrText, 'qrText', ''),
      ],
    );
  });
}
