part of 'pdf_rotate_bloc.dart';

sealed class PdfRotateEvent extends Equatable {
  const PdfRotateEvent();
  @override
  List<Object?> get props => [];
}

final class PdfRotateFilePicked extends PdfRotateEvent {
  const PdfRotateFilePicked();
}

final class PdfRotateAngleChanged extends PdfRotateEvent {
  const PdfRotateAngleChanged(this.angle);
  final int angle;
  @override
  List<Object?> get props => [angle];
}

final class PdfRotatePageToggled extends PdfRotateEvent {
  const PdfRotatePageToggled(this.pageIndex);
  final int pageIndex;
  @override
  List<Object?> get props => [pageIndex];
}

final class PdfRotateSelectAll extends PdfRotateEvent {
  const PdfRotateSelectAll();
}

final class PdfRotateExecute extends PdfRotateEvent {
  const PdfRotateExecute();
}

final class PdfRotateReset extends PdfRotateEvent {
  const PdfRotateReset();
}
