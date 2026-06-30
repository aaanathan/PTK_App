import 'dart:io';

import 'package:equatable/equatable.dart';

enum ImageFormat { jpeg, png, webp, bmp, gif, tiff, ico }

extension ImageFormatExt on ImageFormat {
  String get label => switch (this) {
        ImageFormat.jpeg => 'JPEG',
        ImageFormat.png => 'PNG',
        ImageFormat.webp => 'WebP',
        ImageFormat.bmp => 'BMP',
        ImageFormat.gif => 'GIF',
        ImageFormat.tiff => 'TIFF',
        ImageFormat.ico => 'ICO',
      };

  String get extension => switch (this) {
        ImageFormat.jpeg => 'jpg',
        ImageFormat.png => 'png',
        ImageFormat.webp => 'webp',
        ImageFormat.bmp => 'bmp',
        ImageFormat.gif => 'gif',
        ImageFormat.tiff => 'tiff',
        ImageFormat.ico => 'ico',
      };

  static ImageFormat fromPath(String path) {
    final ext = path.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => ImageFormat.jpeg,
      'png' => ImageFormat.png,
      'webp' => ImageFormat.webp,
      'bmp' => ImageFormat.bmp,
      'gif' => ImageFormat.gif,
      'tiff' || 'tif' => ImageFormat.tiff,
      'ico' => ImageFormat.ico,
      _ => ImageFormat.jpeg,
    };
  }
}

class ImageFile extends Equatable {
  const ImageFile({
    required this.id,
    required this.file,
    required this.name,
    required this.fileSizeBytes,
    required this.width,
    required this.height,
    required this.format,
  });

  final String id;
  final File file;
  final String name;
  final int fileSizeBytes;
  final int width;
  final int height;
  final ImageFormat format;

  double get fileSizeMb => fileSizeBytes / (1024 * 1024);
  String get dimensions => '$width×$height';

  @override
  List<Object?> get props => [id, file.path, name, fileSizeBytes, width, height, format];
}
