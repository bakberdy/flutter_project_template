import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'legal_document_bloc.freezed.dart';
part 'legal_document_event.dart';
part 'legal_document_state.dart';

/// One legal document and the language it is read in.
@injectable
class LegalDocumentBloc extends Bloc<LegalDocumentEvent, LegalDocumentState> {
  LegalDocumentBloc(this._load) : super(const LegalDocumentState()) {
    on<_Started>(
      (event, emit) => _onLoad(
        emit,
        event.code,
        event.languageCode,
        loading: state.copyWith(status: const StateStatus.loading()),
      ),
      transformer: droppable(),
    );
    on<_Retried>(
      (event, emit) => _onLoad(
        emit,
        event.code,
        event.languageCode,
        loading: state.copyWith(retryButton: ButtonStatus.loading),
      ),
      transformer: droppable(),
    );
    on<_LanguageSelected>(_onLanguageSelected, transformer: restartable());
  }

  final LoadLegalDocumentUseCase _load;

  Future<void> _onLoad(
    Emitter<LegalDocumentState> emit,
    String code,
    String languageCode, {
    required LegalDocumentState loading,
  }) async {
    emit(loading);
    final result = await _load(
      LoadLegalDocumentParams(code: code, languageCode: languageCode),
    );
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
        (details) => state.copyWith(
          status: const StateStatus.success(),
          retryButton: ButtonStatus.enabled,
          details: details,
          selectedLanguage: details.document.language,
        ),
      ),
    );
  }

  Future<void> _onLanguageSelected(
    _LanguageSelected event,
    Emitter<LegalDocumentState> emit,
  ) async {
    final shown = state.details;
    if (shown == null) return;
    // A restartable handler: picking the shown language again drops the
    // load of the other one, and the use case answers with the shown one.
    emit(
      state.copyWith(
        loadingLanguage: event.languageCode,
        selectedLanguage: event.languageCode,
      ),
    );
    final result = await _load(
      LoadLegalDocumentParams(
        code: shown.document.code,
        languageCode: event.languageCode,
        shown: shown,
      ),
    );
    if (emit.isDone) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          loadingLanguage: null,
          selectedLanguage: shown.document.language,
          languageFailure: failure,
          failureSerial: state.failureSerial + 1,
        ),
        (details) => state.copyWith(
          loadingLanguage: null,
          selectedLanguage: details.document.language,
          details: details,
        ),
      ),
    );
  }
}
