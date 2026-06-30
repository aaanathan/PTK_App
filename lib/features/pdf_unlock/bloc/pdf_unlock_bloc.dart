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

part 'pdf_unlock_event.dart';
part 'pdf_unlock_state.dart';

class PdfUnlockBloc extends Bloc<PdfUnlockEvent, PdfUnlockState> {
  PdfUnlockBloc() : super(const PdfUnlockState()) {
    on<PdfUnlockFilePicked>(_onFilePicked);
    on<PdfUnlockPasswordChanged>(_onPasswordChanged);
    on<PdfUnlockExecute>(_onExecute);
    on<PdfUnlockReset>(_onReset);
  }

  Future<void> _onFilePicked(
    PdfUnlockFilePicked event,
    Emitter<PdfUnlockState> emit,
  ) async {
    emit(state.copyWith(status: PdfUnlockStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: PdfUnlockStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: PdfUnlockStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onPasswordChanged(PdfUnlockPasswordChanged event, Emitter<PdfUnlockState> emit) {
    emit(state.copyWith(password: event.password));
  }

  Future<void> _onExecute(PdfUnlockExecute event, Emitter<PdfUnlockState> emit) async {
    if (!state.canExecute) return;
    emit(state.copyWith(status: PdfUnlockStatus.processing));
    try {
      final tempDir = await getTemporaryDirectory();
      final baseName = p.basenameWithoutExtension(state.inputFile!.path);
      final outPath = p.join(
        tempDir.path, 'ptk_pdf',
        '${baseName}_unlocked_${const Uuid().v4().substring(0, 8)}.pdf',
      );
      await Directory(p.dirname(outPath)).create(recursive: true);
      final inputBytes = await state.inputFile!.readAsBytes();
      final password = state.password;
      final outputBytes = await Isolate.run(() => _unlockPdf(inputBytes, password));
      final outFile = File(outPath);
      await outFile.writeAsBytes(Uint8List.fromList(outputBytes));
      emit(state.copyWith(status: PdfUnlockStatus.success, outputFile: outFile));
    } catch (e) {
      emit(state.copyWith(
        status: PdfUnlockStatus.failure,
        errorMessage: 'Unlock failed — check that the password is correct.',
      ));
    }
  }

  void _onReset(PdfUnlockReset event, Emitter<PdfUnlockState> emit) {
    emit(const PdfUnlockState());
  }
}

List<int> _unlockPdf(List<int> bytes, String password) {
  final doc = PdfDocument(inputBytes: Uint8List.fromList(bytes), password: password);
  // Save without security removes the password
  final result = doc.saveSync();
  doc.dispose();
  return result;
}
