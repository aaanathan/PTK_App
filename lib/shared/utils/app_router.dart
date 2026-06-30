import 'package:flutter/material.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/features/app_info/view/app_info_screen.dart';
import 'package:ptk_app/features/archive_tools/view/archive_tools_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_tools_screen.dart';
import 'package:ptk_app/features/compress/view/compress_screen.dart';
import 'package:ptk_app/features/image_to_pdf/view/image_to_pdf_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_compress_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_convert_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_crop_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_eraser_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_filter_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_flip_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_resize_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_rotate_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_tools_screen.dart';
import 'package:ptk_app/features/image_tools/view/image_watermark_screen.dart';
import 'package:ptk_app/features/merge/view/merge_screen.dart';
import 'package:ptk_app/features/pdf_edit/view/pdf_edit_screen.dart';
import 'package:ptk_app/features/pdf_page_numbers/view/pdf_page_numbers_screen.dart';
import 'package:ptk_app/features/pdf_protect/view/pdf_protect_screen.dart';
import 'package:ptk_app/features/pdf_rotate/view/pdf_rotate_screen.dart';
import 'package:ptk_app/features/pdf_to_image/view/pdf_to_image_screen.dart';
import 'package:ptk_app/features/pdf_to_md/view/pdf_to_md_screen.dart';
import 'package:ptk_app/features/pdf_to_word/view/pdf_to_word_screen.dart';
import 'package:ptk_app/features/pdf_tools/view/pdf_tools_screen.dart';
import 'package:ptk_app/features/pdf_unlock/view/pdf_unlock_screen.dart';
import 'package:ptk_app/features/pdf_watermark/view/pdf_watermark_screen.dart';
import 'package:ptk_app/features/redact/view/redact_screen.dart';
import 'package:ptk_app/features/reorder/view/reorder_screen.dart';
import 'package:ptk_app/features/signatures/view/signatures_screen.dart';
import 'package:ptk_app/features/split/view/split_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_tools_screen.dart';

abstract final class AppRouter {
  static void goModule(BuildContext context, String moduleId) {
    switch (moduleId) {
      case 'pdf':
        _push(context, const PdfToolsScreen());
      case 'image':
        _push(context, const ImageToolsScreen());
      case 'signatures':
        _push(context, const SignaturesScreen());
      case 'audio':
        _push(context, const AudioToolsScreen());
      case 'video':
        _push(context, const VideoToolsScreen());
      case 'archive':
        _push(context, const ArchiveToolsScreen());
    }
  }

  static void goAppInfo(BuildContext context) {
    _push(context, const AppInfoScreen());
  }

  // PDF tool routes
  static void goMerge(BuildContext context, [PdfDocument? initial]) {
    _push(context, MergeScreen(initialDocument: initial));
  }

  static void goSplit(BuildContext context, PdfDocument document) {
    _push(context, SplitScreen(document: document));
  }

  static void goRedact(BuildContext context, PdfDocument document) {
    _push(context, RedactScreen(document: document));
  }

  static void goCompress(BuildContext context, PdfDocument document) {
    _push(context, CompressScreen(document: document));
  }

  static void goReorder(BuildContext context, PdfDocument document) {
    _push(context, ReorderScreen(document: document));
  }

  static void goPdfToWord(BuildContext context, PdfDocument document) {
    _push(context, PdfToWordScreen(document: document));
  }

  static void goPdfToMd(BuildContext context, PdfDocument document) {
    _push(context, PdfToMdScreen(document: document));
  }

  static void goPdfEdit(BuildContext context, PdfDocument document) {
    _push(context, PdfEditScreen(document: document));
  }

  static void goPdfRotate(BuildContext context) {
    _push(context, const PdfRotateScreen());
  }

  static void goPdfProtect(BuildContext context) {
    _push(context, const PdfProtectScreen());
  }

  static void goPdfUnlock(BuildContext context) {
    _push(context, const PdfUnlockScreen());
  }

  static void goPdfPageNumbers(BuildContext context) {
    _push(context, const PdfPageNumbersScreen());
  }

  static void goPdfWatermark(BuildContext context) {
    _push(context, const PdfWatermarkScreen());
  }

  static void goPdfToImage(BuildContext context, PdfDocument document) {
    _push(context, const PdfToImageScreen());
  }

  static void goImageToPdf(BuildContext context) {
    _push(context, const ImageToPdfScreen());
  }

  // Image tool routes
  static void goImageConvert(BuildContext context) {
    _push(context, const ImageConvertScreen());
  }

  static void goImageResize(BuildContext context) {
    _push(context, const ImageResizeScreen());
  }

  static void goImageCompress(BuildContext context) {
    _push(context, const ImageCompressScreen());
  }

  static void goImageCrop(BuildContext context) {
    _push(context, const ImageCropScreen());
  }

  static void goImageEraser(BuildContext context) {
    _push(context, const ImageEraserScreen());
  }

  static void goImageRotate(BuildContext context) {
    _push(context, const ImageRotateScreen());
  }

  static void goImageFlip(BuildContext context) {
    _push(context, const ImageFlipScreen());
  }

  static void goImageFilter(BuildContext context) {
    _push(context, const ImageFilterScreen());
  }

  static void goImageWatermark(BuildContext context) {
    _push(context, const ImageWatermarkScreen());
  }

  static void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}
