import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_translation.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_document_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'legal_document_bloc.freezed.dart';
part 'legal_document_event.dart';
part 'legal_document_state.dart';

/// One legal document and its languages (BRQ-14 S2.1, S2.2, A4).
@injectable
class LegalDocumentBloc extends Bloc<LegalDocumentEvent, LegalDocumentState> {
  LegalDocumentBloc(this._load) : super(const LegalDocumentState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_LanguageSelected>(_onLanguageSelected, transformer: restartable());
  }

  final LoadLegalDocumentUseCase _load;

  Future<void> _onStarted(
    _Started event,
    Emitter<LegalDocumentState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _load(
      LoadLegalDocumentParams(
        documentType: event.documentType,
        documentId: event.documentId,
        languageCode: event.languageCode,
      ),
    );
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: StateStatus.error(failure),
          failure: failure,
        ),
        (details) => state.copyWith(
          status: const StateStatus.success(),
          failure: null,
          details: details,
        ),
      ),
    );
  }

  Future<void> _onLanguageSelected(
    _LanguageSelected event,
    Emitter<LegalDocumentState> emit,
  ) async {
    final document = state.details?.document;
    if (document == null) return;
    final language = event.translation.language;
    if (language == document.language) {
      // Back to the document shown: the load of the other one is dropped.
      emit(state.copyWith(loadingLanguage: null));
      return;
    }
    emit(state.copyWith(loadingLanguage: language));
    final result = await _load(
      LoadLegalDocumentParams(
        documentType: document.documentType,
        documentId: event.translation.documentId,
        languageCode: language,
      ),
    );
    if (emit.isDone) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          loadingLanguage: null,
          languageFailure: failure,
          failureSerial: state.failureSerial + 1,
        ),
        (details) => state.copyWith(loadingLanguage: null, details: details),
      ),
    );
  }
}
