part of 'pdf_watermark_bloc.dart';

sealed class PdfWatermarkEvent extends Equatable {
  const PdfWatermarkEvent();
  @override
  List<Object?> get props => [];
}

final class PdfWatermarkFilePicked extends PdfWatermarkEvent {
  const PdfWatermarkFilePicked();
}

final class PdfWatermarkTextChanged extends PdfWatermarkEvent {
  const PdfWatermarkTextChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

final class PdfWatermarkOpacityChanged extends PdfWatermarkEvent {
  const PdfWatermarkOpacityChanged(this.opacity);
  final double opacity;
  @override
  List<Object?> get props => [opacity];
}

final class PdfWatermarkFontSizeChanged extends PdfWatermarkEvent {
  const PdfWatermarkFontSizeChanged(this.fontSize);
  final double fontSize;
  @override
  List<Object?> get props => [fontSize];
}

final class PdfWatermarkExecute extends PdfWatermarkEvent {
  const PdfWatermarkExecute();
}

final class PdfWatermarkReset extends PdfWatermarkEvent {
  const PdfWatermarkReset();
}
