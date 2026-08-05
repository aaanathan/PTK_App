import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/entities/pdf_operation_result.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required PdfRepository repository})
      : _repository = repository,
        super(const HomeState()) {
    on<HomeLoadRecent>(_onLoadRecent);
    on<HomeFilePicked>(_onFilePicked);
    on<HomeFileLoaded>(_onFileLoaded);
    on<HomeRemoveRecent>(_onRemoveRecent);
    on<HomeClearOpenedDocument>(_onClearOpened);
  }

  final PdfRepository _repository;

  Future<void> _onLoadRecent(HomeLoadRecent event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    final docs = await _repository.getRecentDocuments();
    emit(state.copyWith(status: HomeStatus.success, recentDocuments: docs));
  }

  Future<void> _onFilePicked(HomeFilePicked event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    final result = await _repository.pickAndOpen();
    switch (result) {
      case PdfOperationSuccess(value: final doc):
        await _repository.addToRecent(doc);
        final updated = await _repository.getRecentDocuments();
        emit(state.copyWith(
          status: HomeStatus.success,
          openedDocument: doc,
          recentDocuments: updated,
          pendingTool: event.pendingTool,
        ));
      case PdfOperationFailure(message: final msg):
        emit(state.copyWith(status: HomeStatus.failure, errorMessage: msg));
    }
  }

  Future<void> _onFileLoaded(HomeFileLoaded event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await _repository.addToRecent(event.document);
    final updated = await _repository.getRecentDocuments();
    emit(state.copyWith(
      status: HomeStatus.success,
      openedDocument: event.document,
      recentDocuments: updated,
      pendingTool: event.pendingTool,
    ));
  }

  Future<void> _onRemoveRecent(
    HomeRemoveRecent event,
    Emitter<HomeState> emit,
  ) async {
    await _repository.removeFromRecent(event.documentId);
    final updated = await _repository.getRecentDocuments();
    emit(state.copyWith(recentDocuments: updated));
  }

  void _onClearOpened(HomeClearOpenedDocument event, Emitter<HomeState> emit) {
    emit(state.copyWith());
  }
}
