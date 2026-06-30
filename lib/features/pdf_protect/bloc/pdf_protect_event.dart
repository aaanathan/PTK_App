part of 'pdf_protect_bloc.dart';

sealed class PdfProtectEvent extends Equatable {
  const PdfProtectEvent();
  @override
  List<Object?> get props => [];
}

final class PdfProtectFilePicked extends PdfProtectEvent {
  const PdfProtectFilePicked();
}

final class PdfProtectPasswordChanged extends PdfProtectEvent {
  const PdfProtectPasswordChanged(this.password);
  final String password;
  @override
  List<Object?> get props => [password];
}

final class PdfProtectExecute extends PdfProtectEvent {
  const PdfProtectExecute();
}

final class PdfProtectReset extends PdfProtectEvent {
  const PdfProtectReset();
}
