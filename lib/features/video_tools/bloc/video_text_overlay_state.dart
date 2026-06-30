part of 'video_text_overlay_bloc.dart';

enum VideoTextOverlayStatus { idle, loading, processing, success, failure }

enum VideoTextPosition {
  topLeft('Top Left'),
  topCenter('Top Center'),
  topRight('Top Right'),
  bottomLeft('Bottom Left'),
  bottomCenter('Bottom Center'),
  bottomRight('Bottom Right');

  const VideoTextPosition(this.label);
  final String label;

  String toDrawtextXY() => switch (this) {
        VideoTextPosition.topLeft => 'x=10:y=10',
        VideoTextPosition.topCenter => 'x=(w-text_w)/2:y=10',
        VideoTextPosition.topRight => 'x=w-text_w-10:y=10',
        VideoTextPosition.bottomLeft => 'x=10:y=h-text_h-10',
        VideoTextPosition.bottomCenter => 'x=(w-text_w)/2:y=h-text_h-10',
        VideoTextPosition.bottomRight => 'x=w-text_w-10:y=h-text_h-10',
      };
}

final class VideoTextOverlayState extends Equatable {
  const VideoTextOverlayState({
    this.status = VideoTextOverlayStatus.idle,
    this.inputFile,
    this.overlayText = '',
    this.position = VideoTextPosition.bottomCenter,
    this.fontSize = 32.0,
    this.outputFile,
    this.errorMessage,
  });

  final VideoTextOverlayStatus status;
  final File? inputFile;
  final String overlayText;
  final VideoTextPosition position;
  final double fontSize;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;
  bool get isReady => hasInput && overlayText.trim().isNotEmpty;

  VideoTextOverlayState copyWith({
    VideoTextOverlayStatus? status,
    File? inputFile,
    String? overlayText,
    VideoTextPosition? position,
    double? fontSize,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoTextOverlayState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        overlayText: overlayText ?? this.overlayText,
        position: position ?? this.position,
        fontSize: fontSize ?? this.fontSize,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, inputFile?.path, overlayText, position, fontSize, outputFile?.path, errorMessage];
}
