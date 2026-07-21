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

final class PdfTextReplacementAdded extends PdfEditEvent {
  const PdfTextReplacementAdded({
    required this.pageNumber,
    required this.findText,
    required this.replaceText,
    required this.fontSize,
    required this.colorARGB,
    this.backgroundColorARGB = 0xFFFFFFFF,
    this.normalizedX,
    this.normalizedY,
    this.normalizedWidth,
    this.normalizedHeight,
    this.fontName,
    this.isBold = false,
    this.isItalic = false,
  });

  final int pageNumber;
  final String findText;
  final String replaceText;
  final double fontSize;
  final int colorARGB;
  final int backgroundColorARGB;
  final double? normalizedX;
  final double? normalizedY;
  final double? normalizedWidth;
  final double? normalizedHeight;
  final String? fontName;
  final bool isBold;
  final bool isItalic;

  @override
  List<Object?> get props => [
        pageNumber,
        findText,
        replaceText,
        fontSize,
        colorARGB,
        backgroundColorARGB,
        normalizedX,
        normalizedY,
        normalizedWidth,
        normalizedHeight,
        fontName,
        isBold,
        isItalic,
      ];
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
