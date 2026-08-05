import 'package:flutter/material.dart';
import 'package:ptk_app/core/modules/app_module.dart';

abstract final class ModuleRegistry {
  static const pdf = AppModule(
    id: 'pdf',
    name: 'PDF Tools',
    description: 'Merge, split, redact, compress, rotate, protect and convert PDFs on-device',
    icon: Icons.picture_as_pdf_rounded,
    color: Color(0xFF2563EB),
    toolCount: 15,
  );

  static const image = AppModule(
    id: 'image',
    name: 'Image Tools',
    description: 'Convert, resize, compress, crop, rotate, flip and filter images offline',
    icon: Icons.image_rounded,
    color: Color(0xFF7C3AED),
    toolCount: 9,
  );

  static const signatures = AppModule(
    id: 'signatures',
    name: 'Signatures',
    description: 'Create, manage and apply your signatures to documents offline',
    icon: Icons.draw_rounded,
    color: Color(0xFFEA580C),
    toolCount: 1,
  );

  static const audio = AppModule(
    id: 'audio',
    name: 'Audio Tools',
    description: 'Trim, merge, convert and process audio files entirely on-device',
    icon: Icons.audio_file_rounded,
    color: Color(0xFF059669),
    toolCount: 8,
  );

  static const video = AppModule(
    id: 'video',
    name: 'Video Tools',
    description: 'Trim, merge, compress, rotate and overlay text on videos offline',
    icon: Icons.video_file_rounded,
    color: Color(0xFFE11D48),
    toolCount: 10,
  );

  static const archive = AppModule(
    id: 'archive',
    name: 'Archive Tools',
    description: 'Create ZIP archives and extract ZIP, TAR, GZ files on-device',
    icon: Icons.folder_zip_rounded,
    color: Color(0xFF0891B2),
    toolCount: 2,
  );

  static const qrcode = AppModule(
    id: 'qrcode',
    name: 'QR & Barcode',
    description: 'Generate customizable QR Codes and Barcodes offline',
    icon: Icons.qr_code_2_rounded,
    color: Color(0xFFDB2777),
    toolCount: 2,
  );

  static const all = [pdf, image, signatures, audio, video, archive, qrcode];
}
