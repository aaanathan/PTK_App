import 'package:equatable/equatable.dart';

sealed class RedactionRegion extends Equatable {
  const RedactionRegion({required this.pageNumber});
  // 1-indexed page number.
  final int pageNumber;
}

final class TextRedactionRegion extends RedactionRegion {
  const TextRedactionRegion({required super.pageNumber, required this.searchText});
  final String searchText;

  @override
  List<Object?> get props => [pageNumber, searchText];
}

final class RectRedactionRegion extends RedactionRegion {
  const RectRedactionRegion({
    required super.pageNumber,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  // Normalised coordinates (0.0–1.0) relative to the page dimensions.
  final double left;
  final double top;
  final double right;
  final double bottom;

  @override
  List<Object?> get props => [pageNumber, left, top, right, bottom];
}
