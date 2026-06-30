import 'dart:io';

import 'package:equatable/equatable.dart';

class PdfDocument extends Equatable {
  const PdfDocument({
    required this.id,
    required this.file,
    required this.name,
    required this.pageCount,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  final String id;
  final File file;
  final String name;
  final int pageCount;
  final int fileSizeBytes;
  final DateTime createdAt;

  String get fileSizeMb => (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2);

  PdfDocument copyWith({
    String? id,
    File? file,
    String? name,
    int? pageCount,
    int? fileSizeBytes,
    DateTime? createdAt,
  }) {
    return PdfDocument(
      id: id ?? this.id,
      file: file ?? this.file,
      name: name ?? this.name,
      pageCount: pageCount ?? this.pageCount,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, file.path, name, pageCount, fileSizeBytes, createdAt];
}
