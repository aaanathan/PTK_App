part of 'pdf_page_numbers_bloc.dart';

enum PageNumberPosition { bottomCenter, bottomLeft, bottomRight, topCenter, topLeft, topRight }

sealed class PdfPageNumbersEvent extends Equatable {
  const PdfPageNumbersEvent();
  @override
  List<Object?> get props => [];
}

final class PdfPageNumbersFilePicked extends PdfPageNumbersEvent {
  const PdfPageNumbersFilePicked();
}

final class PdfPageNumbersPositionChanged extends PdfPageNumbersEvent {
  const PdfPageNumbersPositionChanged(this.position);
  final PageNumberPosition position;
  @override
  List<Object?> get props => [position];
}

final class PdfPageNumbersFontSizeChanged extends PdfPageNumbersEvent {
  const PdfPageNumbersFontSizeChanged(this.fontSize);
  final double fontSize;
  @override
  List<Object?> get props => [fontSize];
}

final class PdfPageNumbersExecute extends PdfPageNumbersEvent {
  const PdfPageNumbersExecute();
}

final class PdfPageNumbersReset extends PdfPageNumbersEvent {
  const PdfPageNumbersReset();
}
