import 'package:flutter/material.dart';
import 'package:ptk_app/shared/utils/app_router.dart';
import 'package:ptk_app/features/video_tools/view/video_trim_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_merge_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_rotate_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_crop_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_resize_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_compress_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_convert_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_speed_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_volume_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_text_overlay_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_trim_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_merge_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_convert_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_volume_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_speed_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_reverse_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_extract_screen.dart';
import 'package:ptk_app/features/audio_tools/view/voice_recorder_screen.dart';
import 'package:ptk_app/features/archive_tools/view/archive_create_screen.dart';
import 'package:ptk_app/features/archive_tools/view/archive_extract_screen.dart';
import 'package:ptk_app/features/pdf_tools/view/pdf_tools_screen.dart';

enum AppToolId {
  // PDF
  pdfMerge,
  pdfSplit,
  pdfRedact,
  pdfCompress,
  pdfReorder,
  pdfRotate,
  pdfProtect,
  pdfUnlock,
  pdfPageNumbers,
  pdfWatermark,
  pdfToImage,
  imageToPdf,
  pdfToWord,
  pdfToMd,
  pdfEdit,

  // Image
  imageConvert,
  imageResize,
  imageCompress,
  imageCrop,
  imageRotate,
  imageFlip,
  imageFilter,
  imageWatermark,
  imageEraser,

  // Video
  videoTrim,
  videoMerge,
  videoRotate,
  videoCrop,
  videoResize,
  videoCompress,
  videoConvert,
  videoSpeed,
  videoVolume,
  videoTextOverlay,

  // Audio
  audioTrim,
  audioMerge,
  audioConvert,
  audioVolume,
  audioSpeed,
  audioReverse,
  audioExtract,
  audioRecorder,

  // Archive
  archiveCreate,
  archiveExtract,

  // QR & Barcode
  qrcodeGenerate,
  barcodeGenerate,
}

class AppTool {
  final AppToolId id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String category; // 'pdf', 'image', 'video', 'audio', 'archive'

  const AppTool({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.category,
  });

  void launch(BuildContext context) {
    switch (id) {
      // PDF
      case AppToolId.pdfMerge:
        AppRouter.goMerge(context);
      case AppToolId.pdfSplit:
        _navToPdfToolsWithInitialTool(context, 'split');
      case AppToolId.pdfRedact:
        _navToPdfToolsWithInitialTool(context, 'redact');
      case AppToolId.pdfCompress:
        _navToPdfToolsWithInitialTool(context, 'compress');
      case AppToolId.pdfReorder:
        _navToPdfToolsWithInitialTool(context, 'reorder');
      case AppToolId.pdfRotate:
        AppRouter.goPdfRotate(context);
      case AppToolId.pdfProtect:
        AppRouter.goPdfProtect(context);
      case AppToolId.pdfUnlock:
        AppRouter.goPdfUnlock(context);
      case AppToolId.pdfPageNumbers:
        AppRouter.goPdfPageNumbers(context);
      case AppToolId.pdfWatermark:
        AppRouter.goPdfWatermark(context);
      case AppToolId.pdfToImage:
        _navToPdfToolsWithInitialTool(context, 'pdfToImage');
      case AppToolId.imageToPdf:
        AppRouter.goImageToPdf(context);
      case AppToolId.pdfToWord:
        _navToPdfToolsWithInitialTool(context, 'pdfToWord');
      case AppToolId.pdfToMd:
        _navToPdfToolsWithInitialTool(context, 'pdfToMd');
      case AppToolId.pdfEdit:
        _navToPdfToolsWithInitialTool(context, 'pdfEdit');

      // Image
      case AppToolId.imageConvert:
        AppRouter.goImageConvert(context);
      case AppToolId.imageResize:
        AppRouter.goImageResize(context);
      case AppToolId.imageCompress:
        AppRouter.goImageCompress(context);
      case AppToolId.imageCrop:
        AppRouter.goImageCrop(context);
      case AppToolId.imageRotate:
        AppRouter.goImageRotate(context);
      case AppToolId.imageFlip:
        AppRouter.goImageFlip(context);
      case AppToolId.imageFilter:
        AppRouter.goImageFilter(context);
      case AppToolId.imageWatermark:
        AppRouter.goImageWatermark(context);
      case AppToolId.imageEraser:
        AppRouter.goImageEraser(context);

      // Video
      case AppToolId.videoTrim:
        _push(context, const VideoTrimScreen());
      case AppToolId.videoMerge:
        _push(context, const VideoMergeScreen());
      case AppToolId.videoRotate:
        _push(context, const VideoRotateScreen());
      case AppToolId.videoCrop:
        _push(context, const VideoCropScreen());
      case AppToolId.videoResize:
        _push(context, const VideoResizeScreen());
      case AppToolId.videoCompress:
        _push(context, const VideoCompressScreen());
      case AppToolId.videoConvert:
        _push(context, const VideoConvertScreen());
      case AppToolId.videoSpeed:
        _push(context, const VideoSpeedScreen());
      case AppToolId.videoVolume:
        _push(context, const VideoVolumeScreen());
      case AppToolId.videoTextOverlay:
        _push(context, const VideoTextOverlayScreen());

      // Audio
      case AppToolId.audioTrim:
        _push(context, const AudioTrimScreen());
      case AppToolId.audioMerge:
        _push(context, const AudioMergeScreen());
      case AppToolId.audioConvert:
        _push(context, const AudioConvertScreen());
      case AppToolId.audioVolume:
        _push(context, const AudioVolumeScreen());
      case AppToolId.audioSpeed:
        _push(context, const AudioSpeedScreen());
      case AppToolId.audioReverse:
        _push(context, const AudioReverseScreen());
      case AppToolId.audioExtract:
        _push(context, const AudioExtractScreen());
      case AppToolId.audioRecorder:
        _push(context, const VoiceRecorderScreen());

      // Archive
      case AppToolId.archiveCreate:
        _push(context, const ArchiveCreateScreen());
      case AppToolId.archiveExtract:
        _push(context, const ArchiveExtractScreen());

      // QR & Barcode
      case AppToolId.qrcodeGenerate:
        AppRouter.goQrCodeGenerator(context, initialTab: 0);
      case AppToolId.barcodeGenerate:
        AppRouter.goQrCodeGenerator(context, initialTab: 1);
    }
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      SmoothPageRoute<void>(builder: (_) => screen),
    );
  }

  void _navToPdfToolsWithInitialTool(BuildContext context, String toolName) {
    Navigator.of(context).push(
      SmoothPageRoute<void>(
        builder: (_) => PdfToolsScreen(initialToolName: toolName),
      ),
    );
  }
}

abstract final class AppToolRegistry {
  static const List<AppTool> tools = [
    // PDF
    AppTool(
      id: AppToolId.pdfMerge,
      name: 'Merge PDFs',
      description: 'Combine multiple PDF files into one',
      icon: Icons.call_split_rounded,
      color: Color(0xFF2563EB),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfSplit,
      name: 'Split PDF',
      description: 'Divide into individual pages or ranges',
      icon: Icons.content_cut_rounded,
      color: Color(0xFF7C3AED),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfRedact,
      name: 'Redact',
      description: 'Permanently remove sensitive content',
      icon: Icons.visibility_off_rounded,
      color: Color(0xFFDC2626),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfCompress,
      name: 'Compress',
      description: 'Reduce file size without losing quality',
      icon: Icons.compress_rounded,
      color: Color(0xFF059669),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfReorder,
      name: 'Reorder Pages',
      description: 'Drag, delete or rotate individual pages',
      icon: Icons.swap_vert_rounded,
      color: Color(0xFFD97706),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfRotate,
      name: 'Rotate Pages',
      description: 'Rotate selected pages by 90, 180 or 270 degrees',
      icon: Icons.rotate_right_rounded,
      color: Color(0xFF0891B2),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfProtect,
      name: 'Protect PDF',
      description: 'Encrypt with AES-256 password protection',
      icon: Icons.lock_rounded,
      color: Color(0xFFB45309),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfUnlock,
      name: 'Unlock PDF',
      description: 'Remove password from a protected PDF',
      icon: Icons.lock_open_rounded,
      color: Color(0xFF6D28D9),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfPageNumbers,
      name: 'Add Page Numbers',
      description: 'Stamp page numbers in any position',
      icon: Icons.format_list_numbered_rounded,
      color: Color(0xFF0369A1),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfWatermark,
      name: 'Add Watermark',
      description: 'Overlay diagonal text watermark on all pages',
      icon: Icons.branding_watermark_rounded,
      color: Color(0xFF7C3AED),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfToImage,
      name: 'PDF to Image',
      description: 'Export each page as JPG or PNG',
      icon: Icons.image_rounded,
      color: Color(0xFF059669),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.imageToPdf,
      name: 'Images to PDF',
      description: 'Combine images into a single PDF document',
      icon: Icons.picture_as_pdf_rounded,
      color: Color(0xFF2563EB),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfToWord,
      name: 'PDF to Word',
      description: 'Extract text into an editable .docx file',
      icon: Icons.description_rounded,
      color: Color(0xFF0369A1),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfToMd,
      name: 'PDF to Markdown',
      description: 'Convert content to structured .md text',
      icon: Icons.code_rounded,
      color: Color(0xFF6D28D9),
      category: 'pdf',
    ),
    AppTool(
      id: AppToolId.pdfEdit,
      name: 'Edit PDF',
      description: 'Edit text in place, draw and add text notes',
      icon: Icons.edit_note_rounded,
      color: Color(0xFFE11D48),
      category: 'pdf',
    ),

    // Image
    AppTool(
      id: AppToolId.imageConvert,
      name: 'Convert Format',
      description: 'Change between JPEG, PNG, WebP and BMP',
      icon: Icons.swap_horiz_rounded,
      color: Color(0xFF7C3AED),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageResize,
      name: 'Resize Image',
      description: 'Change dimensions with aspect ratio lock',
      icon: Icons.photo_size_select_large_rounded,
      color: Color(0xFF2563EB),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageCompress,
      name: 'Compress',
      description: 'Reduce file size by adjusting JPEG quality',
      icon: Icons.compress_rounded,
      color: Color(0xFF059669),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageCrop,
      name: 'Crop Image',
      description: 'Cut and frame images with grid guidelines',
      icon: Icons.crop_rounded,
      color: Color(0xFFEA580C),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageRotate,
      name: 'Rotate Image',
      description: 'Rotate by 90, 180 or 270 degrees',
      icon: Icons.rotate_right_rounded,
      color: Color(0xFF0891B2),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageFlip,
      name: 'Flip Image',
      description: 'Mirror horizontally or vertically',
      icon: Icons.flip_rounded,
      color: Color(0xFF0369A1),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageFilter,
      name: 'Filters & Effects',
      description: 'Grayscale, sepia, brightness and contrast',
      icon: Icons.auto_fix_high_rounded,
      color: Color(0xFF6D28D9),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageWatermark,
      name: 'Add Watermark',
      description: 'Overlay custom text watermark on images',
      icon: Icons.branding_watermark_rounded,
      color: Color(0xFFB45309),
      category: 'image',
    ),
    AppTool(
      id: AppToolId.imageEraser,
      name: 'Remove Background',
      description: 'Erase solid or green screen backgrounds',
      icon: Icons.blur_on_rounded,
      color: Color(0xFFDB2777),
      category: 'image',
    ),

    // Video
    AppTool(
      id: AppToolId.videoTrim,
      name: 'Trim Video',
      description: 'Cut video to a specific time range',
      icon: Icons.content_cut_rounded,
      color: Color(0xFF2563EB),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoMerge,
      name: 'Merge Videos',
      description: 'Concatenate multiple video clips into one',
      icon: Icons.call_merge_rounded,
      color: Color(0xFF7C3AED),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoRotate,
      name: 'Rotate Video',
      description: 'Rotate video 90°, 180°, or 270°',
      icon: Icons.rotate_90_degrees_ccw_rounded,
      color: Color(0xFF059669),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoCrop,
      name: 'Crop Video',
      description: 'Remove borders or trim frame edges',
      icon: Icons.crop_rounded,
      color: Color(0xFFEA580C),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoResize,
      name: 'Resize Video',
      description: 'Change video resolution',
      icon: Icons.photo_size_select_large_rounded,
      color: Color(0xFF0369A1),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoCompress,
      name: 'Compress Video',
      description: 'Reduce file size using H.264 encoding',
      icon: Icons.compress_rounded,
      color: Color(0xFF6D28D9),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoConvert,
      name: 'Convert Format',
      description: 'Convert between MP4, MKV, AVI, MOV and more',
      icon: Icons.swap_horiz_rounded,
      color: Color(0xFF0891B2),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoSpeed,
      name: 'Change Speed',
      description: 'Play video faster or slower (0.5x – 2.0x)',
      icon: Icons.speed_rounded,
      color: Color(0xFF15803D),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoVolume,
      name: 'Adjust Volume',
      description: 'Increase, decrease, or mute audio track',
      icon: Icons.volume_up_rounded,
      color: Color(0xFFB45309),
      category: 'video',
    ),
    AppTool(
      id: AppToolId.videoTextOverlay,
      name: 'Add Text Overlay',
      description: 'Burn text onto the video frames',
      icon: Icons.text_fields_rounded,
      color: Color(0xFFDC2626),
      category: 'video',
    ),

    // Audio
    AppTool(
      id: AppToolId.audioTrim,
      name: 'Trim Audio',
      description: 'Cut audio to a specific time range',
      icon: Icons.content_cut_rounded,
      color: Color(0xFF2563EB),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioMerge,
      name: 'Merge Audio',
      description: 'Join multiple audio clips into one',
      icon: Icons.call_merge_rounded,
      color: Color(0xFF7C3AED),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioConvert,
      name: 'Convert Format',
      description: 'Convert between MP3, WAV, AAC, FLAC and more',
      icon: Icons.swap_horiz_rounded,
      color: Color(0xFF059669),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioVolume,
      name: 'Change Volume',
      description: 'Increase or decrease audio loudness',
      icon: Icons.volume_up_rounded,
      color: Color(0xFFEA580C),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioSpeed,
      name: 'Change Speed',
      description: 'Play audio faster or slower (0.5x – 2.0x)',
      icon: Icons.speed_rounded,
      color: Color(0xFF0369A1),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioReverse,
      name: 'Reverse Audio',
      description: 'Play audio backwards',
      icon: Icons.undo_rounded,
      color: Color(0xFF6D28D9),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioExtract,
      name: 'Extract from Video',
      description: 'Save audio track from a video file',
      icon: Icons.audio_file_rounded,
      color: Color(0xFFDC2626),
      category: 'audio',
    ),
    AppTool(
      id: AppToolId.audioRecorder,
      name: 'Voice Recorder',
      description: 'Record audio directly from microphone',
      icon: Icons.mic_rounded,
      color: Color(0xFF0891B2),
      category: 'audio',
    ),

    // Archive
    AppTool(
      id: AppToolId.archiveCreate,
      name: 'Create ZIP',
      description: 'Compress multiple files into a single .zip archive',
      icon: Icons.folder_zip_rounded,
      color: Color(0xFF0891B2),
      category: 'archive',
    ),
    AppTool(
      id: AppToolId.archiveExtract,
      name: 'Extract Archive',
      description: 'Decompress ZIP, TAR, GZ, BZ2 archives',
      icon: Icons.unarchive_rounded,
      color: Color(0xFF7C3AED),
      category: 'archive',
    ),

    // QR & Barcode
    AppTool(
      id: AppToolId.qrcodeGenerate,
      name: 'QR Code Generator',
      description: 'Generate customizable QR Codes offline',
      icon: Icons.qr_code_2_rounded,
      color: Color(0xFFDB2777),
      category: 'qrcode',
    ),
    AppTool(
      id: AppToolId.barcodeGenerate,
      name: 'Barcode Generator',
      description: 'Generate customizable Barcodes offline',
      icon: Icons.line_weight_rounded,
      color: Color(0xFF0891B2),
      category: 'qrcode',
    ),
  ];

  static AppTool? getTool(AppToolId id) {
    try {
      return tools.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static AppTool? getToolByIdString(String idStr) {
    try {
      final id = AppToolId.values.firstWhere((e) => e.name == idStr);
      return getTool(id);
    } catch (_) {
      return null;
    }
  }
}
