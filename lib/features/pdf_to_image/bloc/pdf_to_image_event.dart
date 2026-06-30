part of 'pdf_to_image_bloc.dart';

sealed class PdfToImageEvent extends Equatable {
  const PdfToImageEvent();
  @override
  List<Object?> get props => [];
}

final class PdfToImageFilePicked extends PdfToImageEvent {
  const PdfToImageFilePicked();
}

final class PdfToImageFormatChanged extends PdfToImageEvent {
  const PdfToImageFormatChanged(this.format);
  final String format;
  @override
  List<Object?> get props => [format];
}

final class PdfToImageDpiChanged extends PdfToImageEvent {
  const PdfToImageDpiChanged(this.dpi);
  final int dpi;
  @override
  List<Object?> get props => [dpi];
}

final class PdfToImageExecute extends PdfToImageEvent {
  const PdfToImageExecute();
}

final class PdfToImageReset extends PdfToImageEvent {
  const PdfToImageReset();
}
