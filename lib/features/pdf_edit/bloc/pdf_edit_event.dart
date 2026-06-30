part of 'pdf_edit_bloc.dart';

sealed class PdfEditEvent extends Equatable {
  const PdfEditEvent();

  @override
  List<Object?> get props => [];
}

final class PdfEditPageChanged extends PdfEditEvent {
  const PdfEditPageChanged(this.page);
  final int page;

  @override
  List<Object?> get props => [page];
}

final class PdfEditModeChanged extends PdfEditEvent {
  const PdfEditModeChanged(this.mode);
  final PdfEditMode mode;

  @override
  List<Object?> get props => [mode];
}

final class PdfEditColorChanged extends PdfEditEvent {
  const PdfEditColorChanged(this.colorARGB);
  final int colorARGB;

  @override
  List<Object?> get props => [colorARGB];
}

final class PdfEditStrokeWidthChanged extends PdfEditEvent {
  const PdfEditStrokeWidthChanged(this.width);
  final double width;

  @override
  List<Object?> get props => [width];
}

final class PdfEditStrokeCompleted extends PdfEditEvent {
  const PdfEditStrokeCompleted({
    required this.pageNumber,
    required this.normalizedPoints,
  });
  final int pageNumber;
  final List<double> normalizedPoints;

  @override
  List<Object?> get props => [pageNumber, normalizedPoints];
}

final class PdfEditTextAdded extends PdfEditEvent {
  const PdfEditTextAdded({
    required this.pageNumber,
    required this.normalizedX,
    required this.normalizedY,
    required this.text,
    required this.fontSize,
  });
  final int pageNumber;
  final double normalizedX;
  final double normalizedY;
  final String text;
  final double fontSize;

  @override
  List<Object?> get props =>
      [pageNumber, normalizedX, normalizedY, text, fontSize];
}

final class PdfEditUndo extends PdfEditEvent {
  const PdfEditUndo();
}

final class PdfEditExecute extends PdfEditEvent {
  const PdfEditExecute();
}

final class PdfEditReset extends PdfEditEvent {
  const PdfEditReset();
}
