import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/shared/utils/app_router.dart';

class PdfIntentHandler {
  static const _channel = MethodChannel('com.ptk.ptk_app/pdf_open');
  static PdfRepository? _repository;
  static bool _initialized = false;

  static void initialize(PdfRepository repository, {required bool showSplash}) {
    if (_initialized) return;
    _initialized = true;
    _repository = repository;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openPdf') {
        final String? path = call.arguments as String?;
        if (path != null) {
          await _handlePdfPath(path);
        }
      }
    });

    // Check for pending PDF from a cold-start launch
    final delayMs = showSplash ? 3000 : 500;
    Future.delayed(Duration(milliseconds: delayMs), _checkPendingPdf);
  }

  static Future<void> _checkPendingPdf() async {
    try {
      final String? path = await _channel.invokeMethod<String>('getPendingPdfPath');
      if (path != null) {
        await _handlePdfPath(path);
      }
    } catch (e) {
      debugPrint('Error checking pending PDF: $e');
    }
  }

  static Future<void> _handlePdfPath(String path) async {
    final repository = _repository;
    if (repository == null) return;

    try {
      final result = await repository.openFromFile(File(path));
      switch (result) {
        case PdfOperationSuccess(value: final pdfDocument):
          final context = AppRouter.navigatorKey.currentContext;
          if (context != null && context.mounted) {
            AppRouter.goPdfToolsWithDocument(context, pdfDocument);
          }
        case PdfOperationFailure(message: final msg):
          debugPrint('Failed to open PDF from intent: $msg');
      }
    } catch (e) {
      debugPrint('Error parsing PDF from intent path: $e');
    }
  }
}
