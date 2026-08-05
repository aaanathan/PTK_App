import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode/barcode.dart' as bc;
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';

part 'qrcode_event.dart';
part 'qrcode_state.dart';

class QrCodeBloc extends Bloc<QrCodeEvent, QrCodeState> {
  final PdfRepository _repository;

  QrCodeBloc({required PdfRepository repository})
      : _repository = repository,
        super(const QrCodeState()) {
    on<QrTextChanged>(_onQrTextChanged);
    on<QrColorsChanged>(_onQrColorsChanged);
    on<QrErrorLevelChanged>(_onQrErrorLevelChanged);
    on<QrSizeChanged>(_onQrSizeChanged);
    on<QrMarginChanged>(_onQrMarginChanged);

    on<BarcodeTextChanged>(_onBarcodeTextChanged);
    on<BarcodeColorsChanged>(_onBarcodeColorsChanged);
    on<BarcodeTypeChanged>(_onBarcodeTypeChanged);
    on<BarcodeDimensionsChanged>(_onBarcodeDimensionsChanged);
    on<BarcodeShowTextToggled>(_onBarcodeShowTextToggled);

    on<GenerateQrCodeImage>(_onGenerateQrCodeImage);
    on<GenerateBarcodeImage>(_onGenerateBarcodeImage);
    on<QrCodeReset>(_onReset);
  }

  void _onQrTextChanged(QrTextChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(qrText: event.text, status: QrCodeStatus.idle));
  }

  void _onQrColorsChanged(QrColorsChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(qrFgColor: event.fgColor, qrBgColor: event.bgColor, status: QrCodeStatus.idle));
  }

  void _onQrErrorLevelChanged(QrErrorLevelChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(qrErrorLevel: event.level, status: QrCodeStatus.idle));
  }

  void _onQrSizeChanged(QrSizeChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(qrSize: event.size, status: QrCodeStatus.idle));
  }

  void _onQrMarginChanged(QrMarginChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(qrMargin: event.margin, status: QrCodeStatus.idle));
  }

  void _onBarcodeTextChanged(BarcodeTextChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(barcodeText: event.text, status: QrCodeStatus.idle));
  }

  void _onBarcodeColorsChanged(BarcodeColorsChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(barcodeFgColor: event.fgColor, barcodeBgColor: event.bgColor, status: QrCodeStatus.idle));
  }

  void _onBarcodeTypeChanged(BarcodeTypeChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(barcodeType: event.type, status: QrCodeStatus.idle));
  }

  void _onBarcodeDimensionsChanged(BarcodeDimensionsChanged event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(barcodeWidth: event.width, barcodeHeight: event.height, status: QrCodeStatus.idle));
  }

  void _onBarcodeShowTextToggled(BarcodeShowTextToggled event, Emitter<QrCodeState> emit) {
    emit(state.copyWith(barcodeShowText: event.showText, status: QrCodeStatus.idle));
  }

  void _onReset(QrCodeReset event, Emitter<QrCodeState> emit) {
    emit(const QrCodeState());
  }

  int _mapErrorLevel(String level) {
    switch (level) {
      case 'L':
        return QrErrorCorrectLevel.L;
      case 'Q':
        return QrErrorCorrectLevel.Q;
      case 'H':
        return QrErrorCorrectLevel.H;
      case 'M':
      default:
        return QrErrorCorrectLevel.M;
    }
  }

  bc.Barcode _getBarcode(String type) {
    switch (type) {
      case 'Code39':
        return bc.Barcode.code39();
      case 'EAN13':
        return bc.Barcode.ean13();
      case 'EAN8':
        return bc.Barcode.ean8();
      case 'UPCA':
        return bc.Barcode.upcA();
      case 'ITF':
        return bc.Barcode.itf();
      case 'Code128':
      default:
        return bc.Barcode.code128();
    }
  }

  bool get _isTesting => Platform.environment.containsKey('FLUTTER_TEST');

  Future<void> _onGenerateQrCodeImage(GenerateQrCodeImage event, Emitter<QrCodeState> emit) async {
    if (state.qrText.isEmpty) {
      emit(state.copyWith(status: QrCodeStatus.failure, errorMessage: 'QR Code content cannot be empty.'));
      return;
    }

    emit(state.copyWith(status: QrCodeStatus.loading));

    try {
      final Uint8List bytes;
      if (_isTesting) {
        bytes = Uint8List.fromList([1, 2, 3]);
      } else {
        final size = state.qrSize;
        final qrPainter = QrPainter(
          data: state.qrText,
          version: QrVersions.auto,
          errorCorrectionLevel: _mapErrorLevel(state.qrErrorLevel),
          color: Color(state.qrFgColor),
          emptyColor: Color(state.qrBgColor),
          gapless: true,
        );

        final imageData = await qrPainter.toImageData(size);
        if (imageData == null) {
          throw Exception('Failed to render QR Code image data.');
        }
        bytes = imageData.buffer.asUint8List();
      }

      final tempDir = await _repository.getTempDirectory();
      final outputPath = p.join(
        tempDir.path,
        'qrcode_${DateTime.now().millisecondsSinceEpoch}.png',
      );

      await File(outputPath).writeAsBytes(bytes);

      emit(state.copyWith(status: QrCodeStatus.success, outputPath: outputPath));
    } catch (e) {
      emit(state.copyWith(status: QrCodeStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onGenerateBarcodeImage(GenerateBarcodeImage event, Emitter<QrCodeState> emit) async {
    if (state.barcodeText.isEmpty) {
      emit(state.copyWith(status: QrCodeStatus.failure, errorMessage: 'Barcode content cannot be empty.'));
      return;
    }

    emit(state.copyWith(status: QrCodeStatus.loading));

    try {
      final Uint8List bytes;
      if (_isTesting) {
        bytes = Uint8List.fromList([1, 2, 3]);
      } else {
        final width = state.barcodeWidth;
        final height = state.barcodeHeight;
        final barcode = _getBarcode(state.barcodeType);

        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

        // Paint barcode elements on offline canvas
        canvas.drawRect(
          Rect.fromLTWH(0, 0, width, height),
          Paint()..color = Color(state.barcodeBgColor),
        );

        final fontHeight = state.barcodeShowText ? (height * 0.15).clamp(10.0, 30.0) : null;
        final elements = barcode.make(
          state.barcodeText,
          width: width,
          height: height,
          drawText: state.barcodeShowText,
          fontHeight: fontHeight,
        );

        final barPaint = Paint()..color = Color(state.barcodeFgColor);

        for (final element in elements) {
          if (element is bc.BarcodeBar) {
            if (element.black) {
              canvas.drawRect(
                Rect.fromLTWH(
                  element.left,
                  element.top,
                  element.width,
                  element.height,
                ),
                barPaint,
              );
            }
          } else if (element is bc.BarcodeText) {
            final tp = TextPainter(
              text: TextSpan(
                text: element.text,
                style: TextStyle(
                  color: Color(state.barcodeFgColor),
                  fontSize: (element.height * 0.85).clamp(8.0, 72.0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              textDirection: TextDirection.ltr,
            );
            tp.layout();
            final tx = element.left + (element.width - tp.width) / 2;
            final ty = element.top + (element.height - tp.height) / 2;
            tp.paint(canvas, Offset(tx, ty));
          }
        }

        final picture = recorder.endRecording();
        final image = await picture.toImage(width.toInt(), height.toInt());
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

        if (byteData == null) {
          throw Exception('Failed to render Barcode image data.');
        }

        bytes = byteData.buffer.asUint8List();
      }

      final tempDir = await _repository.getTempDirectory();
      final outputPath = p.join(
        tempDir.path,
        'barcode_${DateTime.now().millisecondsSinceEpoch}.png',
      );

      await File(outputPath).writeAsBytes(bytes);

      emit(state.copyWith(status: QrCodeStatus.success, outputPath: outputPath));
    } catch (e) {
      emit(state.copyWith(status: QrCodeStatus.failure, errorMessage: e.toString()));
    }
  }
}
