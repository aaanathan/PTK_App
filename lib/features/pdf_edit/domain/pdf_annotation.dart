import 'package:equatable/equatable.dart';

class PdfAnnotationStroke extends Equatable {
  const PdfAnnotationStroke({
    required this.pageNumber,
    required this.colorARGB,
    required this.width,
    required this.normalizedPoints,
  });

  final int pageNumber;
  final int colorARGB;
  final double width;
  final List<double> normalizedPoints; // [x0, y0, x1, y1, ...] normalized 0-1

  @override
  List<Object?> get props => [pageNumber, colorARGB, width, normalizedPoints];
}

class PdfAnnotationText extends Equatable {
  const PdfAnnotationText({
    required this.pageNumber,
    required this.normalizedX,
    required this.normalizedY,
    required this.text,
    required this.fontSize,
    required this.colorARGB,
  });

  final int pageNumber;
  final double normalizedX;
  final double normalizedY;
  final String text;
  final double fontSize; // in PDF points
  final int colorARGB;

  @override
  List<Object?> get props =>
      [pageNumber, normalizedX, normalizedY, text, fontSize, colorARGB];
}

class PdfTextReplacement extends Equatable {
  const PdfTextReplacement({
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

  final int pageNumber; // 0 for all pages, or specific page number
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
