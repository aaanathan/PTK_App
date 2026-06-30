part of 'pdf_unlock_bloc.dart';

sealed class PdfUnlockEvent extends Equatable {
  const PdfUnlockEvent();
  @override
  List<Object?> get props => [];
}

final class PdfUnlockFilePicked extends PdfUnlockEvent {
  const PdfUnlockFilePicked();
}

final class PdfUnlockPasswordChanged extends PdfUnlockEvent {
  const PdfUnlockPasswordChanged(this.password);
  final String password;
  @override
  List<Object?> get props => [password];
}

final class PdfUnlockExecute extends PdfUnlockEvent {
  const PdfUnlockExecute();
}

final class PdfUnlockReset extends PdfUnlockEvent {
  const PdfUnlockReset();
}
