part of 'qrcode_bloc.dart';

enum QrCodeStatus { idle, loading, success, failure }

class QrCodeState extends Equatable {
  const QrCodeState({
    this.qrText = '',
    this.qrFgColor = 0xFF6200EA, // default deep indigo
    this.qrBgColor = 0xFFFFFFFF, // default white
    this.qrErrorLevel = 'M',
    this.qrSize = 512,
    this.qrMargin = 2,
    this.barcodeText = '',
    this.barcodeFgColor = 0xFF000000, // default black
    this.barcodeBgColor = 0xFFFFFFFF, // default white
    this.barcodeType = 'Code128',
    this.barcodeWidth = 600,
    this.barcodeHeight = 200,
    this.barcodeShowText = true,
    this.status = QrCodeStatus.idle,
    this.outputPath = '',
    this.errorMessage,
  });

  final String qrText;
  final int qrFgColor;
  final int qrBgColor;
  final String qrErrorLevel;
  final double qrSize;
  final double qrMargin;

  final String barcodeText;
  final int barcodeFgColor;
  final int barcodeBgColor;
  final String barcodeType;
  final double barcodeWidth;
  final double barcodeHeight;
  final bool barcodeShowText;

  final QrCodeStatus status;
  final String outputPath;
  final String? errorMessage;

  QrCodeState copyWith({
    String? qrText,
    int? qrFgColor,
    int? qrBgColor,
    String? qrErrorLevel,
    double? qrSize,
    double? qrMargin,
    String? barcodeText,
    int? barcodeFgColor,
    int? barcodeBgColor,
    String? barcodeType,
    double? barcodeWidth,
    double? barcodeHeight,
    bool? barcodeShowText,
    QrCodeStatus? status,
    String? outputPath,
    String? errorMessage,
  }) {
    return QrCodeState(
      qrText: qrText ?? this.qrText,
      qrFgColor: qrFgColor ?? this.qrFgColor,
      qrBgColor: qrBgColor ?? this.qrBgColor,
      qrErrorLevel: qrErrorLevel ?? this.qrErrorLevel,
      qrSize: qrSize ?? this.qrSize,
      qrMargin: qrMargin ?? this.qrMargin,
      barcodeText: barcodeText ?? this.barcodeText,
      barcodeFgColor: barcodeFgColor ?? this.barcodeFgColor,
      barcodeBgColor: barcodeBgColor ?? this.barcodeBgColor,
      barcodeType: barcodeType ?? this.barcodeType,
      barcodeWidth: barcodeWidth ?? this.barcodeWidth,
      barcodeHeight: barcodeHeight ?? this.barcodeHeight,
      barcodeShowText: barcodeShowText ?? this.barcodeShowText,
      status: status ?? this.status,
      outputPath: outputPath ?? this.outputPath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        qrText,
        qrFgColor,
        qrBgColor,
        qrErrorLevel,
        qrSize,
        qrMargin,
        barcodeText,
        barcodeFgColor,
        barcodeBgColor,
        barcodeType,
        barcodeWidth,
        barcodeHeight,
        barcodeShowText,
        status,
        outputPath,
        errorMessage,
      ];
}
