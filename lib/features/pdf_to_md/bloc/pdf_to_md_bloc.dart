import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sfpdf;
import 'package:uuid/uuid.dart';

part 'pdf_to_md_event.dart';
part 'pdf_to_md_state.dart';

class PdfToMdBloc extends Bloc<PdfToMdEvent, PdfToMdState> {
  PdfToMdBloc({required PdfDocument document})
      : super(PdfToMdState(document: document)) {
    on<PdfToMdExecute>(_onExecute);
    on<PdfToMdReset>(_onReset);
  }

  Future<void> _onExecute(
    PdfToMdExecute event,
    Emitter<PdfToMdState> emit,
  ) async {
    emit(state.copyWith(status: PdfToMdStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.document.file.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_pdf',
        '${baseName}_${const Uuid().v4().substring(0, 8)}.md',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.document.file.readAsBytes();
      final title = baseName;
      final mdBytes =
          await Isolate.run<Uint8List>(() => _toMarkdown(inputBytes, title));

      final outFile = File(outPath);
      await outFile.writeAsBytes(mdBytes);

      emit(state.copyWith(status: PdfToMdStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: PdfToMdStatus.failure,
        errorMessage: 'Conversion failed: $e',
      ));
    }
  }

  void _onReset(PdfToMdReset event, Emitter<PdfToMdState> emit) {
    emit(PdfToMdState(document: state.document));
  }
}

// ── Isolate-safe top-level function ──────────────────────────────────────────

Uint8List _toMarkdown(Uint8List inputBytes, String title) {
  final doc = sfpdf.PdfDocument(inputBytes: inputBytes);
  final extractor = sfpdf.PdfTextExtractor(doc);
  final pageCount = doc.pages.count;

  final buf = StringBuffer();

  buf.writeln('# $title');
  buf.writeln();
  buf.writeln('> Converted from PDF by PrivacyToolKit — $pageCount page${pageCount == 1 ? '' : 's'}');
  buf.writeln();
  buf.writeln('---');
  buf.writeln();

  for (int i = 0; i < pageCount; i++) {
    final raw = extractor.extractText(startPageIndex: i, endPageIndex: i).trim();
    buf.writeln('## Page ${i + 1}');
    buf.writeln();

    if (raw.isEmpty) {
      buf.writeln('_No extractable text on this page._');
    } else {
      for (final line in raw.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) {
          buf.writeln();
          continue;
        }
        // Short ALL-CAPS lines are likely section headings in the source PDF
        if (trimmed.length < 80 &&
            trimmed == trimmed.toUpperCase() &&
            trimmed.contains(RegExp(r'[A-Z]'))) {
          buf.writeln('### $trimmed');
        } else {
          buf.writeln(trimmed);
        }
      }
    }

    buf.writeln();
    if (i < pageCount - 1) {
      buf.writeln('---');
      buf.writeln();
    }
  }

  doc.dispose();
  return Uint8List.fromList(utf8.encode(buf.toString()));
}
