import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:uuid/uuid.dart';

part 'pdf_to_word_event.dart';
part 'pdf_to_word_state.dart';

class PdfToWordBloc extends Bloc<PdfToWordEvent, PdfToWordState> {
  PdfToWordBloc({required PdfDocument document})
      : super(PdfToWordState(document: document)) {
    on<PdfToWordExecute>(_onExecute);
    on<PdfToWordReset>(_onReset);
  }

  Future<void> _onExecute(
    PdfToWordExecute event,
    Emitter<PdfToWordState> emit,
  ) async {
    emit(state.copyWith(status: PdfToWordStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.document.file.path);
      final outPath = p.join(
        tempDir.path,
        'ptk_pdf',
        '${baseName}_${const Uuid().v4().substring(0, 8)}.docx',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final inputBytes = await state.document.file.readAsBytes();
      final docxBytes = await Isolate.run<Uint8List>(() => _toDocx(inputBytes));

      final outFile = File(outPath);
      await outFile.writeAsBytes(docxBytes);

      emit(state.copyWith(status: PdfToWordStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: PdfToWordStatus.failure,
        errorMessage: 'Conversion failed: $e',
      ));
    }
  }

  void _onReset(PdfToWordReset event, Emitter<PdfToWordState> emit) {
    emit(PdfToWordState(document: state.document));
  }
}

// ── Internal DTOs (isolate-safe, no Flutter types) ────────────────────────────

class _Run {
  const _Run(this.text, {this.bold = false, this.italic = false});
  final String text;
  final bool bold;
  final bool italic;
}

enum _ElemKind { heading, para, tableRow, pageBreak, empty }

class _Elem {
  _Elem.heading(this.level, this.text)
      : kind = _ElemKind.heading,
        runs = const [],
        cells = const [];
  _Elem.para(this.runs)
      : kind = _ElemKind.para,
        level = 0,
        text = '',
        cells = const [];
  _Elem.tableRow(this.cells)
      : kind = _ElemKind.tableRow,
        level = 0,
        text = '',
        runs = const [];
  _Elem.pageBreak()
      : kind = _ElemKind.pageBreak,
        level = 0,
        text = '',
        runs = const [],
        cells = const [];
  _Elem.empty()
      : kind = _ElemKind.empty,
        level = 0,
        text = '',
        runs = const [],
        cells = const [];

  final _ElemKind kind;
  final int level; // 1, 2, 3  (for heading)
  final String text; // (for heading)
  final List<_Run> runs; // (for para)
  final List<String> cells; // (for tableRow)
}

// ── Isolate entry point ───────────────────────────────────────────────────────

Uint8List _toDocx(Uint8List inputBytes) {
  final doc = sf.PdfDocument(inputBytes: inputBytes);
  final extractor = sf.PdfTextExtractor(doc);
  final pageCount = doc.pages.count;

  final elements = <_Elem>[];

  for (int pageIndex = 0; pageIndex < pageCount; pageIndex++) {
    final lines = extractor.extractTextLines(
      startPageIndex: pageIndex,
      endPageIndex: pageIndex,
    );

    if (lines.isEmpty) continue;
    if (pageIndex > 0) elements.add(_Elem.pageBreak());

    _processPage(lines, elements);
  }

  doc.dispose();
  return _buildDocxBytes(elements);
}

// ── Per-page processing ───────────────────────────────────────────────────────

void _processPage(List<sf.TextLine> lines, List<_Elem> out) {
  if (lines.isEmpty) return;

  // Body font size = median of all non-empty line font sizes
  final sizes = lines
      .where((l) => l.text.trim().isNotEmpty && l.fontSize > 0)
      .map((l) => l.fontSize)
      .toList()
    ..sort();
  final medianSize = sizes.isEmpty ? 12.0 : sizes[sizes.length ~/ 2];

  // Build table regions: map of line-index → column-X-positions
  final tableLineToColPositions = _buildTableRegions(lines);

  int i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final text = line.text.trim();

    if (text.isEmpty) {
      out.add(_Elem.empty());
      i++;
      continue;
    }

    // ── Table row ────────────────────────────────────────────────────────────
    if (tableLineToColPositions.containsKey(i)) {
      final colPositions = tableLineToColPositions[i]!;
      out.add(_Elem.tableRow(_cellsFromLine(line, colPositions)));
      i++;
      continue;
    }

    // ── Heading ──────────────────────────────────────────────────────────────
    if (_isHeadingLine(line, medianSize)) {
      out.add(_Elem.heading(_headingLevel(line, medianSize), text));
      i++;
      continue;
    }

    // ── Body paragraph ───────────────────────────────────────────────────────
    out.add(_Elem.para(_runsFromLine(line)));
    i++;
  }
}

// ── Heading helpers ───────────────────────────────────────────────────────────

bool _isHeadingLine(sf.TextLine line, double medianSize) {
  final text = line.text.trim();
  if (text.isEmpty || text.length > 200) return false;
  final ratio = medianSize > 0 ? line.fontSize / medianSize : 1.0;
  if (ratio >= 1.2) return true;
  // Bold-only lines shorter than 100 chars also qualify
  final isBold = line.fontStyle.contains(sf.PdfFontStyle.bold);
  return isBold && text.length < 100 && ratio >= 1.05;
}

int _headingLevel(sf.TextLine line, double medianSize) {
  final ratio = medianSize > 0 ? line.fontSize / medianSize : 1.0;
  if (ratio >= 2.0) return 1;
  if (ratio >= 1.5) return 2;
  return 3;
}

// ── Run building (per-word bold / italic) ─────────────────────────────────────

List<_Run> _runsFromLine(sf.TextLine line) {
  if (line.wordCollection.isEmpty) {
    return [_Run(line.text.trim())];
  }

  final runs = <_Run>[];
  for (int i = 0; i < line.wordCollection.length; i++) {
    final word = line.wordCollection[i];
    final wordText = i < line.wordCollection.length - 1
        ? '${word.text} '
        : word.text;
    if (wordText.trim().isEmpty) continue;
    final bold = word.fontStyle.contains(sf.PdfFontStyle.bold);
    final italic = word.fontStyle.contains(sf.PdfFontStyle.italic);
    // Merge consecutive runs with identical style
    if (runs.isNotEmpty &&
        runs.last.bold == bold &&
        runs.last.italic == italic) {
      runs[runs.length - 1] =
          _Run(runs.last.text + wordText, bold: bold, italic: italic);
    } else {
      runs.add(_Run(wordText, bold: bold, italic: italic));
    }
  }
  return runs.isEmpty ? [_Run(line.text.trim())] : runs;
}

// ── Table detection (word-level spatial analysis) ─────────────────────────────

/// A single word extracted from the page with its exact position.
class _PWord {
  const _PWord(this.text, this.x, this.y, this.right, this.bottom,
      this.bold, this.italic, this.lineIdx);
  final String text;
  final double x, y, right, bottom;
  final bool bold, italic;
  final int lineIdx; // source TextLine index
}

/// A detected table row: column start-X positions + row-band index.
class _TableRow {
  const _TableRow(this.colPositions, this.bandIdx, this.lineIndices);
  final List<double> colPositions;
  final int bandIdx;
  final Set<int> lineIndices; // which TextLines contribute to this row
}

/// Returns map: lineIndex → column X-positions.
/// Only lines that are part of a detected table (≥2 consecutive rows) appear here.
/// Multi-line-cell rows share the same column positions entry.
Map<int, List<double>> _buildTableRegions(List<sf.TextLine> lines) {
  if (lines.isEmpty) return {};

  // ── Step 1: collect all words with bounding-box positions ─────────────────
  final allWords = <_PWord>[];
  for (int li = 0; li < lines.length; li++) {
    for (final w in lines[li].wordCollection) {
      if (w.text.trim().isEmpty) continue;
      allWords.add(_PWord(
        w.text,
        w.bounds.left, w.bounds.top, w.bounds.right, w.bounds.bottom,
        w.fontStyle.contains(sf.PdfFontStyle.bold),
        w.fontStyle.contains(sf.PdfFontStyle.italic),
        li,
      ));
    }
  }
  if (allWords.isEmpty) return {};

  // ── Step 2: layout metrics ─────────────────────────────────────────────────
  final pageWidth = allWords.map((w) => w.right).reduce(math.max);
  // Average word height → row-band Y-tolerance (words within 60 % of a glyph
  // height are considered on the same row, handles slight baseline variation).
  final avgH = allWords.map((w) => w.bottom - w.y).reduce((a, b) => a + b) /
      allWords.length;
  final rowTol = avgH * 0.6;
  // Minimum gap to separate columns: ≥4 % of page width, never below 18 pt.
  final colGapMin = math.max(pageWidth * 0.04, 18.0);

  // ── Step 3: cluster words into Y-bands (table rows) ───────────────────────
  final byY = allWords.toList()..sort((a, b) => a.y.compareTo(b.y));
  final bands = <List<_PWord>>[];
  var band = [byY.first];
  var bandBottom = byY.first.bottom;
  for (int i = 1; i < byY.length; i++) {
    final w = byY[i];
    if (w.y < bandBottom - rowTol) {
      band.add(w);
      if (w.bottom > bandBottom) bandBottom = w.bottom;
    } else {
      bands.add(band);
      band = [w];
      bandBottom = w.bottom;
    }
  }
  bands.add(band);

  // ── Step 4: detect column structure in each Y-band ────────────────────────
  // A band is "columnar" when it has ≥2 word groups separated by large X-gaps.
  final bandCols = <int, List<double>>{}; // bandIdx → col start-X list
  for (int bi = 0; bi < bands.length; bi++) {
    final bnd = bands[bi];
    final byX = bnd.toList()..sort((a, b) => a.x.compareTo(b.x));
    if (byX.length < 2) continue;

    final gaps = <double>[];
    for (int i = 0; i < byX.length - 1; i++) {
      gaps.add(byX[i + 1].x - byX[i].right);
    }
    final avgGap = gaps.reduce((a, b) => a + b) / gaps.length;
    final threshold = math.max(avgGap * 2.5, colGapMin);
    final maxGap = gaps.reduce(math.max);
    if (maxGap < threshold) continue;

    final colStarts = <double>[byX.first.x];
    for (int i = 0; i < gaps.length; i++) {
      if (gaps[i] >= threshold) colStarts.add(byX[i + 1].x);
    }
    if (colStarts.length >= 2) bandCols[bi] = colStarts;
  }
  if (bandCols.isEmpty) return {};

  // ── Step 5: group consecutive columnar bands into table regions ────────────
  // Column structures are "compatible" when their leftmost column aligns and
  // each position in the shorter list has a match in the longer list (allows
  // empty cells that produce fewer detected columns in a row).
  final tableRows = <_TableRow>[];
  final biKeys = bandCols.keys.toList()..sort();

  int k = 0;
  while (k < biKeys.length) {
    final startK = k;
    final baseCols = bandCols[biKeys[k]]!;
    int j = k + 1;
    while (j < biKeys.length &&
        biKeys[j] <= biKeys[j - 1] + 2 && // allow 1 empty band in between
        _colsCompatible(baseCols,
            bandCols[biKeys[j]] ?? baseCols, pageWidth * 0.10)) {
      j++;
    }
    if (j - startK >= 2) {
      for (int m = startK; m < j; m++) {
        final bi = biKeys[m];
        final lineSet = bands[bi].map((w) => w.lineIdx).toSet();
        tableRows.add(_TableRow(baseCols, bi, lineSet));
      }
    }
    k = j;
  }
  if (tableRows.isEmpty) return {};

  // ── Step 6: build lineIndex → colPositions map ────────────────────────────
  // Lines not in any columnar band but sandwiched between table rows (multi-
  // line cell continuation) inherit the column structure of their table region.
  final result = <int, List<double>>{};
  for (final row in tableRows) {
    for (final li in row.lineIndices) {
      result[li] = row.colPositions;
    }
  }
  // Fill in TextLines whose words fell in non-columnar bands but lie between
  // two table rows (they are continuation lines of a multi-line cell).
  if (tableRows.length >= 2) {
    final sortedRows = tableRows.toList()
      ..sort((a, b) => a.bandIdx.compareTo(b.bandIdx));
    for (int i = 0; i < sortedRows.length - 1; i++) {
      final r1 = sortedRows[i];
      final r2 = sortedRows[i + 1];
      if (r2.bandIdx - r1.bandIdx <= 2) {
        // Any TextLine between r1 and r2 that isn't already mapped
        final maxLi1 = r1.lineIndices.reduce(math.max);
        final minLi2 = r2.lineIndices.reduce(math.min);
        for (int li = maxLi1 + 1; li < minLi2; li++) {
          if (!result.containsKey(li) && lines[li].text.trim().isNotEmpty) {
            result[li] = r1.colPositions;
          }
        }
      }
    }
  }
  return result;
}

/// Whether two column-position lists describe the same table structure.
/// Allows ≤1 column difference (missing column = empty cell).
bool _colsCompatible(List<double> a, List<double> b, double tolerance) {
  if (a.isEmpty || b.isEmpty) return false;
  if ((a.length - b.length).abs() > 1) return false;
  // First (leftmost) column must match — it anchors the table.
  if ((a.first - b.first).abs() > tolerance) return false;
  // Each position in the shorter list needs a match in the longer.
  final shorter = a.length <= b.length ? a : b;
  final longer = a.length > b.length ? a : b;
  int matched = 0;
  for (final pos in shorter) {
    if (longer.any((lp) => (pos - lp).abs() <= tolerance)) matched++;
  }
  return matched >= shorter.length - 1; // allow 1 unmatched
}

/// Assign words from a TextLine to table cells using column start-X positions.
List<String> _cellsFromLine(sf.TextLine line, List<double> colPositions) {
  final cells = List<String>.filled(colPositions.length, '');
  final sorted = line.wordCollection.toList()
    ..sort((a, b) => a.bounds.left.compareTo(b.bounds.left));

  // Assignment tolerance: 40 % of the narrowest inter-column gap.
  double minGap = 9999;
  for (int i = 0; i < colPositions.length - 1; i++) {
    final g = colPositions[i + 1] - colPositions[i];
    if (g < minGap) minGap = g;
  }
  final tol = minGap * 0.4;

  for (final word in sorted) {
    int col = 0;
    for (int i = colPositions.length - 1; i >= 0; i--) {
      if (word.bounds.left >= colPositions[i] - tol) {
        col = i;
        break;
      }
    }
    cells[col] =
        cells[col].isEmpty ? word.text : '${cells[col]} ${word.text}';
  }
  return cells;
}

// ── XML helpers ───────────────────────────────────────────────────────────────

// Strips XML 1.0 forbidden control chars then escapes reserved chars.
String _x(String s) {
  final buf = StringBuffer();
  for (final rune in s.runes) {
    if (rune == 0x9 ||
        rune == 0xA ||
        rune == 0xD ||
        (rune >= 0x20 && rune <= 0xD7FF) ||
        (rune >= 0xE000 && rune <= 0xFFFD) ||
        (rune >= 0x10000 && rune <= 0x10FFFF)) {
      buf.writeCharCode(rune);
    }
  }
  return buf
      .toString()
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}

// ── DOCX builder ─────────────────────────────────────────────────────────────

Uint8List _buildDocxBytes(List<_Elem> elements) {
  final body = StringBuffer();

  // Track table state: are we currently inside a table?
  bool inTable = false;

  void closeTableIfOpen() {
    if (inTable) {
      body.write('</w:tbl>');
      inTable = false;
    }
  }

  for (final elem in elements) {
    switch (elem.kind) {
      case _ElemKind.pageBreak:
        closeTableIfOpen();
        body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');

      case _ElemKind.heading:
        closeTableIfOpen();
        final styleId = switch (elem.level) {
          1 => 'Heading1',
          2 => 'Heading2',
          _ => 'Heading3',
        };
        body
          ..write('<w:p>')
          ..write('<w:pPr><w:pStyle w:val="$styleId"/></w:pPr>')
          ..write('<w:r><w:t xml:space="preserve">${_x(elem.text)}</w:t></w:r>')
          ..write('</w:p>');

      case _ElemKind.para:
        closeTableIfOpen();
        body.write('<w:p>');
        for (final run in elem.runs) {
          if (run.bold || run.italic) {
            body.write('<w:r><w:rPr>');
            if (run.bold) body.write('<w:b/>');
            if (run.italic) body.write('<w:i/>');
            body.write('</w:rPr>');
          } else {
            body.write('<w:r>');
          }
          body
            ..write('<w:t xml:space="preserve">${_x(run.text)}</w:t>')
            ..write('</w:r>');
        }
        body.write('</w:p>');

      case _ElemKind.tableRow:
        if (!inTable) {
          body
            ..write('<w:tbl>')
            ..write('<w:tblPr>')
            ..write('<w:tblW w:w="5000" w:type="pct"/>')
            ..write('<w:tblBorders>')
            ..write(_border('top'))
            ..write(_border('left'))
            ..write(_border('bottom'))
            ..write(_border('right'))
            ..write(_border('insideH'))
            ..write(_border('insideV'))
            ..write('</w:tblBorders>')
            ..write('</w:tblPr>');
          inTable = true;
        }
        body.write('<w:tr>');
        for (final cell in elem.cells) {
          body
            ..write('<w:tc>')
            ..write('<w:tcPr><w:tcW w:w="0" w:type="auto"/></w:tcPr>')
            ..write('<w:p><w:r><w:t xml:space="preserve">${_x(cell)}</w:t></w:r></w:p>')
            ..write('</w:tc>');
        }
        body.write('</w:tr>');

      case _ElemKind.empty:
        closeTableIfOpen();
        body.write('<w:p><w:pPr><w:spacing w:after="0"/></w:pPr></w:p>');
    }
  }

  closeTableIfOpen();
  body.write('<w:sectPr/>');

  // ── Assemble DOCX files ──────────────────────────────────────────────────

  final documentXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:body>${body.toString()}</w:body>'
      '</w:document>';

  const stylesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      // ── defaults ──
      '<w:docDefaults>'
      '<w:rPrDefault><w:rPr>'
      '<w:sz w:val="24"/><w:szCs w:val="24"/><w:lang w:val="en-US"/>'
      '</w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr>'
      '<w:spacing w:after="160" w:line="276" w:lineRule="auto"/>'
      '</w:pPr></w:pPrDefault>'
      '</w:docDefaults>'
      // ── Normal ──
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
      '<w:name w:val="Normal"/>'
      '</w:style>'
      // ── Heading 1 ──
      '<w:style w:type="paragraph" w:styleId="Heading1">'
      '<w:name w:val="heading 1"/>'
      '<w:basedOn w:val="Normal"/>'
      '<w:next w:val="Normal"/>'
      '<w:pPr><w:outlineLvl w:val="0"/>'
      '<w:spacing w:before="480" w:after="160"/>'
      '</w:pPr>'
      '<w:rPr><w:b/><w:sz w:val="48"/><w:szCs w:val="48"/>'
      '<w:color w:val="1E3A8A"/></w:rPr>'
      '</w:style>'
      // ── Heading 2 ──
      '<w:style w:type="paragraph" w:styleId="Heading2">'
      '<w:name w:val="heading 2"/>'
      '<w:basedOn w:val="Normal"/>'
      '<w:next w:val="Normal"/>'
      '<w:pPr><w:outlineLvl w:val="1"/>'
      '<w:spacing w:before="360" w:after="120"/>'
      '</w:pPr>'
      '<w:rPr><w:b/><w:sz w:val="36"/><w:szCs w:val="36"/>'
      '<w:color w:val="2563EB"/></w:rPr>'
      '</w:style>'
      // ── Heading 3 ──
      '<w:style w:type="paragraph" w:styleId="Heading3">'
      '<w:name w:val="heading 3"/>'
      '<w:basedOn w:val="Normal"/>'
      '<w:next w:val="Normal"/>'
      '<w:pPr><w:outlineLvl w:val="2"/>'
      '<w:spacing w:before="240" w:after="80"/>'
      '</w:pPr>'
      '<w:rPr><w:b/><w:sz w:val="28"/><w:szCs w:val="28"/></w:rPr>'
      '</w:style>'
      '</w:styles>';

  const settingsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:compat>'
      '<w:compatSetting w:name="compatibilityMode"'
      ' w:uri="http://schemas.microsoft.com/office/word" w:val="15"/>'
      '</w:compat>'
      '</w:settings>';

  const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels"'
      ' ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml"'
      ' ContentType="application/vnd.openxmlformats-officedocument'
      '.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml"'
      ' ContentType="application/vnd.openxmlformats-officedocument'
      '.wordprocessingml.styles+xml"/>'
      '<Override PartName="/word/settings.xml"'
      ' ContentType="application/vnd.openxmlformats-officedocument'
      '.wordprocessingml.settings+xml"/>'
      '</Types>';

  const rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships'
      ' xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1"'
      ' Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"'
      ' Target="word/document.xml"/>'
      '</Relationships>';

  const wordRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships'
      ' xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1"'
      ' Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles"'
      ' Target="styles.xml"/>'
      '<Relationship Id="rId2"'
      ' Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings"'
      ' Target="settings.xml"/>'
      '</Relationships>';

  final archive = Archive();

  void addEntry(String name, String content) {
    final bytes = utf8.encode(content);
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  addEntry('[Content_Types].xml', contentTypes);
  addEntry('_rels/.rels', rootRels);
  addEntry('word/document.xml', documentXml);
  addEntry('word/styles.xml', stylesXml);
  addEntry('word/settings.xml', settingsXml);
  addEntry('word/_rels/document.xml.rels', wordRels);

  return Uint8List.fromList(ZipEncoder().encode(archive));
}

String _border(String pos) =>
    '<w:$pos w:val="single" w:sz="4" w:space="0" w:color="auto"/>';
