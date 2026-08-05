part of 'qrcode_bloc.dart';

abstract class QrCodeEvent extends Equatable {
  const QrCodeEvent();

  @override
  List<Object?> get props => [];
}

class QrTextChanged extends QrCodeEvent {
  final String text;
  const QrTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}

class QrColorsChanged extends QrCodeEvent {
  final int fgColor;
  final int bgColor;
  const QrColorsChanged({required this.fgColor, required this.bgColor});

  @override
  List<Object?> get props => [fgColor, bgColor];
}

class QrErrorLevelChanged extends QrCodeEvent {
  final String level;
  const QrErrorLevelChanged(this.level);

  @override
  List<Object?> get props => [level];
}

class QrSizeChanged extends QrCodeEvent {
  final double size;
  const QrSizeChanged(this.size);

  @override
  List<Object?> get props => [size];
}

class QrMarginChanged extends QrCodeEvent {
  final double margin;
  const QrMarginChanged(this.margin);

  @override
  List<Object?> get props => [margin];
}

class BarcodeTextChanged extends QrCodeEvent {
  final String text;
  const BarcodeTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}

class BarcodeColorsChanged extends QrCodeEvent {
  final int fgColor;
  final int bgColor;
  const BarcodeColorsChanged({required this.fgColor, required this.bgColor});

  @override
  List<Object?> get props => [fgColor, bgColor];
}

class BarcodeTypeChanged extends QrCodeEvent {
  final String type;
  const BarcodeTypeChanged(this.type);

  @override
  List<Object?> get props => [type];
}

class BarcodeDimensionsChanged extends QrCodeEvent {
  final double width;
  final double height;
  const BarcodeDimensionsChanged({required this.width, required this.height});

  @override
  List<Object?> get props => [width, height];
}

class BarcodeShowTextToggled extends QrCodeEvent {
  final bool showText;
  const BarcodeShowTextToggled(this.showText);

  @override
  List<Object?> get props => [showText];
}

class GenerateQrCodeImage extends QrCodeEvent {
  const GenerateQrCodeImage();
}

class GenerateBarcodeImage extends QrCodeEvent {
  const GenerateBarcodeImage();
}

class QrCodeReset extends QrCodeEvent {
  const QrCodeReset();
}
