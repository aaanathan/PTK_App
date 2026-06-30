part of 'image_to_pdf_bloc.dart';

sealed class ImageToPdfEvent extends Equatable {
  const ImageToPdfEvent();
  @override
  List<Object?> get props => [];
}

final class ImageToPdfFilesAdded extends ImageToPdfEvent {
  const ImageToPdfFilesAdded();
}

final class ImageToPdfFileRemoved extends ImageToPdfEvent {
  const ImageToPdfFileRemoved(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

final class ImageToPdfExecute extends ImageToPdfEvent {
  const ImageToPdfExecute();
}

final class ImageToPdfReset extends ImageToPdfEvent {
  const ImageToPdfReset();
}
