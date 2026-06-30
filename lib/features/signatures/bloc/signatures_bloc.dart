import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:ptk_app/features/signatures/bloc/signatures_event.dart';
import 'package:ptk_app/features/signatures/bloc/signatures_state.dart';
import 'package:ptk_app/features/signatures/domain/signature_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:uuid/uuid.dart';

class SignaturesBloc extends Bloc<SignaturesEvent, SignaturesState> {
  SignaturesBloc() : super(const SignaturesState()) {
    on<SignaturesLoad>(_onLoad);
    on<SignaturesSaveDrawing>(_onSaveDrawing);
    on<SignaturesImportImage>(_onImportImage);
    on<SignaturesDelete>(_onDelete);
    on<SignaturesFilePicked>(_onFilePicked);
    on<SignaturesPageChanged>(_onPageChanged);
    on<SignaturesSelectSignature>(_onSelectSignature);
    on<SignaturesUpdateOverlayPosition>(_onUpdateOverlayPosition);
    on<SignaturesApplyExecute>(_onApplyExecute);
    on<SignaturesReset>(_onReset);
  }

  static const _prefKey = 'saved_signatures_list';

  Future<void> _onLoad(
    SignaturesLoad event,
    Emitter<SignaturesState> emit,
  ) async {
    emit(state.copyWith(status: SignaturesStatus.loading));
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_prefKey) ?? [];
      final list = rawList.map((item) {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        return SignatureModel.fromJson(decoded);
      }).toList();

      emit(state.copyWith(
        status: SignaturesStatus.idle,
        savedSignatures: list,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to load signatures: $e',
      ));
    }
  }

  Future<void> _onSaveDrawing(
    SignaturesSaveDrawing event,
    Emitter<SignaturesState> emit,
  ) async {
    emit(state.copyWith(status: SignaturesStatus.loading));
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final sigDir = Directory(p.join(appDir.path, 'signatures'));
      await sigDir.create(recursive: true);

      final id = const Uuid().v4();
      final filePath = p.join(sigDir.path, 'sig_$id.png');

      final file = File(filePath);
      await file.writeAsBytes(event.pngBytes);

      final newSig = SignatureModel(
        id: id,
        filePath: filePath,
        createdAt: DateTime.now(),
      );

      final updated = [...state.savedSignatures, newSig];
      await _saveToPrefs(updated);

      emit(state.copyWith(
        status: SignaturesStatus.idle,
        savedSignatures: updated,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to save drawing: $e',
      ));
    }
  }

  Future<void> _onImportImage(
    SignaturesImportImage event,
    Emitter<SignaturesState> emit,
  ) async {
    emit(state.copyWith(status: SignaturesStatus.loading));
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      if (result == null || result.files.isEmpty) {
        emit(state.copyWith(status: SignaturesStatus.idle));
        return;
      }

      final pickedFile = File(result.files.first.path!);

      final appDir = await getApplicationDocumentsDirectory();
      final sigDir = Directory(p.join(appDir.path, 'signatures'));
      await sigDir.create(recursive: true);

      final id = const Uuid().v4();
      final ext = p.extension(pickedFile.path).toLowerCase();
      final filePath = p.join(sigDir.path, 'sig_$id$ext');

      // Copy imported signature to our secure documents folder
      await pickedFile.copy(filePath);

      final newSig = SignatureModel(
        id: id,
        filePath: filePath,
        createdAt: DateTime.now(),
      );

      final updated = [...state.savedSignatures, newSig];
      await _saveToPrefs(updated);

      emit(state.copyWith(
        status: SignaturesStatus.idle,
        savedSignatures: updated,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to import signature: $e',
      ));
    }
  }

  Future<void> _onDelete(
    SignaturesDelete event,
    Emitter<SignaturesState> emit,
  ) async {
    try {
      final sigToDelete = state.savedSignatures.firstWhere((s) => s.id == event.id);
      final file = File(sigToDelete.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      final updated = state.savedSignatures.where((s) => s.id != event.id).toList();
      await _saveToPrefs(updated);

      emit(state.copyWith(
        savedSignatures: updated,
        selectedSignatureId:
            state.selectedSignatureId == event.id ? null : state.selectedSignatureId,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to delete signature: $e',
      ));
    }
  }

  Future<void> _onFilePicked(
    SignaturesFilePicked event,
    Emitter<SignaturesState> emit,
  ) async {
    emit(state.copyWith(status: SignaturesStatus.loading));
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'bmp'],
      );
      if (result == null || result.files.isEmpty) {
        emit(state.copyWith(status: SignaturesStatus.idle));
        return;
      }

      final file = File(result.files.first.path!);
      final ext = p.extension(file.path).toLowerCase();
      final isPdf = ext == '.pdf';

      int pages = 1;
      if (isPdf) {
        final doc = await pdfx.PdfDocument.openFile(file.path);
        pages = doc.pagesCount;
        await doc.close();
      }

      emit(SignaturesState(
        savedSignatures: state.savedSignatures,
        inputFile: file,
        isPdf: isPdf,
        pageCount: pages,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to pick document: $e',
      ));
    }
  }

  void _onPageChanged(SignaturesPageChanged event, Emitter<SignaturesState> emit) {
    emit(state.copyWith(currentPage: event.page));
  }

  void _onSelectSignature(SignaturesSelectSignature event, Emitter<SignaturesState> emit) {
    emit(state.copyWith(
      selectedSignatureId: event.signatureId,
      // Reset position/size defaults when selecting
      overlayX: 0.35,
      overlayY: 0.35,
      overlayW: 0.30,
      overlayH: 0.15,
    ));
  }

  void _onUpdateOverlayPosition(
    SignaturesUpdateOverlayPosition event,
    Emitter<SignaturesState> emit,
  ) {
    emit(state.copyWith(
      overlayX: event.x.clamp(0.0, 1.0 - state.overlayW),
      overlayY: event.y.clamp(0.0, 1.0 - state.overlayH),
      overlayW: event.width.clamp(0.05, 0.95),
      overlayH: event.height.clamp(0.05, 0.95),
    ));
  }

  Future<void> _onApplyExecute(
    SignaturesApplyExecute event,
    Emitter<SignaturesState> emit,
  ) async {
    if (state.inputFile == null || state.selectedSignature == null) return;
    emit(state.copyWith(status: SignaturesStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final ext = state.isPdf ? 'pdf' : 'png';
      final outPath = p.join(
        tempDir.path,
        state.isPdf ? 'ptk_pdf' : 'ptk_img',
        '${baseName}_signed_${const Uuid().v4().substring(0, 8)}.$ext',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);

      final docPath = state.inputFile!.path;
      final sigPath = state.selectedSignature!.filePath;
      final page = state.currentPage;
      final x = state.overlayX;
      final y = state.overlayY;
      final w = state.overlayW;
      final h = state.overlayH;

      if (state.isPdf) {
        await Isolate.run(
          () => _burnSignaturePdfIsolate(docPath, sigPath, outPath, page, x, y, w, h),
        );
      } else {
        await Isolate.run(
          () => _burnSignatureImageIsolate(docPath, sigPath, outPath, x, y, w, h),
        );
      }

      emit(state.copyWith(
        status: SignaturesStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SignaturesStatus.failure,
        errorMessage: 'Failed to apply signature: $e',
      ));
    }
  }

  void _onReset(SignaturesReset event, Emitter<SignaturesState> emit) {
    emit(SignaturesState(savedSignatures: state.savedSignatures));
  }

  Future<void> _saveToPrefs(List<SignatureModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = list.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_prefKey, rawList);
  }
}

// ── Isolates ─────────────────────────────────────────────────────────────────

void _burnSignaturePdfIsolate(
  String inputDocPath,
  String sigPath,
  String outPath,
  int pageNumber,
  double normX,
  double normY,
  double normW,
  double normH,
) {
  final docBytes = File(inputDocPath).readAsBytesSync();
  final sigBytes = File(sigPath).readAsBytesSync();

  final doc = sf.PdfDocument(inputBytes: docBytes);
  final page = doc.pages[pageNumber - 1];

  final pageWidth = page.size.width;
  final pageHeight = page.size.height;

  final bitmap = sf.PdfBitmap(sigBytes);

  page.graphics.drawImage(
    bitmap,
    Rect.fromLTWH(
      normX * pageWidth,
      normY * pageHeight,
      normW * pageWidth,
      normH * pageHeight,
    ),
  );

  final saved = doc.saveSync();
  doc.dispose();
  File(outPath).writeAsBytesSync(saved);
}

void _burnSignatureImageIsolate(
  String inputDocPath,
  String sigPath,
  String outPath,
  double normX,
  double normY,
  double normW,
  double normH,
) {
  final inputBytes = File(inputDocPath).readAsBytesSync();
  final sigBytes = File(sigPath).readAsBytesSync();

  final imgOriginal = img.decodeImage(inputBytes);
  if (imgOriginal == null) throw Exception('Unsupported original image format');

  final imgSig = img.decodeImage(sigBytes);
  if (imgSig == null) throw Exception('Unsupported signature image format');

  final targetW = (normW * imgOriginal.width).round();
  final targetH = (normH * imgOriginal.height).round();

  final resizedSig = img.copyResize(imgSig, width: targetW, height: targetH);

  final dstX = (normX * imgOriginal.width).round();
  final dstY = (normY * imgOriginal.height).round();

  img.compositeImage(
    imgOriginal,
    resizedSig,
    dstX: dstX,
    dstY: dstY,
  );

  final ext = p.extension(inputDocPath).toLowerCase();
  final List<int> encoded;
  if (ext == '.png') {
    encoded = img.encodePng(imgOriginal);
  } else {
    encoded = img.encodeJpg(imgOriginal, quality: 95);
  }

  File(outPath).writeAsBytesSync(encoded);
}
