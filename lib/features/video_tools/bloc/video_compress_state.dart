part of 'video_compress_bloc.dart';

enum VideoCompressStatus { idle, loading, processing, success, failure }

enum VideoCompressQuality {
  high('High quality', 23),
  medium('Medium quality', 28),
  low('Low quality', 35);

  const VideoCompressQuality(this.label, this.crf);
  final String label;
  final int crf;
}

final class VideoCompressState extends Equatable {
  const VideoCompressState({
    this.status = VideoCompressStatus.idle,
    this.inputFile,
    this.quality = VideoCompressQuality.medium,
    this.outputFile,
    this.errorMessage,
  });

  final VideoCompressStatus status;
  final File? inputFile;
  final VideoCompressQuality quality;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  VideoCompressState copyWith({
    VideoCompressStatus? status,
    File? inputFile,
    VideoCompressQuality? quality,
    File? outputFile,
    String? errorMessage,
  }) =>
      VideoCompressState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        quality: quality ?? this.quality,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, inputFile?.path, quality, outputFile?.path, errorMessage];
}
