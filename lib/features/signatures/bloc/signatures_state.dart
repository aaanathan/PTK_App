import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:ptk_app/features/signatures/domain/signature_model.dart';

enum SignaturesStatus { idle, loading, processing, success, failure }

final class SignaturesState extends Equatable {
  const SignaturesState({
    this.status = SignaturesStatus.idle,
    this.savedSignatures = const [],
    this.inputFile,
    this.isPdf = false,
    this.currentPage = 1,
    this.pageCount = 0,
    this.selectedSignatureId,
    this.overlayX = 0.35,
    this.overlayY = 0.35,
    this.overlayW = 0.30,
    this.overlayH = 0.15,
    this.outputFile,
    this.errorMessage,
  });

  final SignaturesStatus status;
  final List<SignatureModel> savedSignatures;
  final File? inputFile;
  final bool isPdf;
  final int currentPage;
  final int pageCount;
  final String? selectedSignatureId;
  final double overlayX;
  final double overlayY;
  final double overlayW;
  final double overlayH;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  SignatureModel? get selectedSignature {
    if (selectedSignatureId == null) return null;
    for (final sig in savedSignatures) {
      if (sig.id == selectedSignatureId) return sig;
    }
    return null;
  }

  SignaturesState copyWith({
    SignaturesStatus? status,
    List<SignatureModel>? savedSignatures,
    File? inputFile,
    bool? isPdf,
    int? currentPage,
    int? pageCount,
    String? selectedSignatureId,
    double? overlayX,
    double? overlayY,
    double? overlayW,
    double? overlayH,
    File? outputFile,
    String? errorMessage,
  }) {
    return SignaturesState(
      status: status ?? this.status,
      savedSignatures: savedSignatures ?? this.savedSignatures,
      inputFile: inputFile ?? this.inputFile,
      isPdf: isPdf ?? this.isPdf,
      currentPage: currentPage ?? this.currentPage,
      pageCount: pageCount ?? this.pageCount,
      selectedSignatureId: selectedSignatureId ?? this.selectedSignatureId,
      overlayX: overlayX ?? this.overlayX,
      overlayY: overlayY ?? this.overlayY,
      overlayW: overlayW ?? this.overlayW,
      overlayH: overlayH ?? this.overlayH,
      outputFile: outputFile ?? this.outputFile,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        savedSignatures,
        inputFile?.path,
        isPdf,
        currentPage,
        pageCount,
        selectedSignatureId,
        overlayX,
        overlayY,
        overlayW,
        overlayH,
        outputFile?.path,
        errorMessage,
      ];
}
