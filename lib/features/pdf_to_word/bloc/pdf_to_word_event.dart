part of 'pdf_to_word_bloc.dart';

sealed class PdfToWordEvent extends Equatable {
  const PdfToWordEvent();
  @override
  List<Object?> get props => [];
}

final class PdfToWordExecute extends PdfToWordEvent {
  const PdfToWordExecute();
}

final class PdfToWordReset extends PdfToWordEvent {
  const PdfToWordReset();
}
