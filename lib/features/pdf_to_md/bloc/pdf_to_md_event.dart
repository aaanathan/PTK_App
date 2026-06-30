part of 'pdf_to_md_bloc.dart';

sealed class PdfToMdEvent extends Equatable {
  const PdfToMdEvent();
  @override
  List<Object?> get props => [];
}

final class PdfToMdExecute extends PdfToMdEvent {
  const PdfToMdExecute();
}

final class PdfToMdReset extends PdfToMdEvent {
  const PdfToMdReset();
}
