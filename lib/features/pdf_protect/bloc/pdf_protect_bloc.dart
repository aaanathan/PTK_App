import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';

part 'pdf_protect_event.dart';
part 'pdf_protect_state.dart';

class PdfProtectBloc extends Bloc<PdfProtectEvent, PdfProtectState> {
  PdfProtectBloc() : super(const PdfProtectState()) {
    on<PdfProtectFilePicked>(_onFilePicked);
    on<PdfProtectPasswordChanged>(_onPasswordChanged);
    on<PdfProtectExecute>(_onExecute);
    on<PdfProtectReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfProtectFilePicked event,
    Emitter<PdfProtectState> emit,
  ) async {
    emit(state.copyWith(status: PdfProtectStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfProtectStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: PdfProtectStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onPasswordChanged(PdfProtectPasswordChanged event, Emitter<PdfProtectState> emit) {
    emit(state.copyWith(password: event.password));
  }

  Future<void> _onExecute(PdfProtectExecute event, Emitter<PdfProtectState> emit) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: PdfProtectStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path, 'ptk_pdf',
        '${baseName}_protected_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final password = state.password;
      final outputBytes = await Isolate.run(() => _protectPdf(inputBytes, password));
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: PdfProtectStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(status: PdfProtectStatus.failure, errorMessage: 'Protection failed: $e'));
    }
  }

  void _onReset(PdfProtectReset event, Emitter<PdfProtectState> emit) {
    emit(const PdfProtectState());
  }
}

List<int> _protectPdf(List<int> bytes, String password) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes));
  doc.security.algorithm = PdfEncryptionAlgorithm.aesx256Bit;
  doc.security.userPassword = password;
  doc.security.ownerPassword = password;
  final result = doc.saveSync();
  doc.dispose();
  return result;
}
