import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

sealed class SignaturesEvent extends Equatable {
  const SignaturesEvent();
  @override
  List<Object?> get props => [];
}

final class SignaturesLoad extends SignaturesEvent {
  const SignaturesLoad();
}

final class SignaturesSaveDrawing extends SignaturesEvent {
  const SignaturesSaveDrawing(this.pngBytes);
  final Uint8List pngBytes;

  @override
  List<Object?> get props => [pngBytes];
}

final class SignaturesImportImage extends SignaturesEvent {
  const SignaturesImportImage();
}

final class SignaturesDelete extends SignaturesEvent {
  const SignaturesDelete(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

final class SignaturesFilePicked extends SignaturesEvent {
  const SignaturesFilePicked();
}

final class SignaturesPageChanged extends SignaturesEvent {
  const SignaturesPageChanged(this.page);
  final int page;

  @override
  List<Object?> get props => [page];
}

final class SignaturesSelectSignature extends SignaturesEvent {
  const SignaturesSelectSignature(this.signatureId);
  final String? signatureId;

  @override
  List<Object?> get props => [signatureId];
}

final class SignaturesUpdateOverlayPosition extends SignaturesEvent {
  const SignaturesUpdateOverlayPosition({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final double x; // normalized 0.0 to 1.0 relative to page width
  final double y; // normalized 0.0 to 1.0 relative to page height
  final double width; // normalized width relative to page width
  final double height; // normalized height relative to page height

  @override
  List<Object?> get props => [x, y, width, height];
}

final class SignaturesApplyExecute extends SignaturesEvent {
  const SignaturesApplyExecute();
}

final class SignaturesReset extends SignaturesEvent {
  const SignaturesReset();
}
