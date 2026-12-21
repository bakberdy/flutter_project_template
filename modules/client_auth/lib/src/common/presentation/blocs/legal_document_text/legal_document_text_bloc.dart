import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'legal_document_text_bloc.freezed.dart';
part 'legal_document_text_event.dart';
part 'legal_document_text_state.dart';

/// The text of one legal document shown in a sheet.
@injectable
class LegalDocumentTextBloc
    extends Bloc<LegalDocumentTextEvent, LegalDocumentTextState> {
  LegalDocumentTextBloc(this._load) : super(const LegalDocumentTextState()) {
    on<_Started>(_onStarted, transformer: droppable());
  }

  final LoadLegalDocumentTextUseCase _load;

  Future<void> _onStarted(
    _Started event,
    Emitter<LegalDocumentTextState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _load(
      LoadLegalDocumentTextParams(
        documentId: event.documentId,
        languageCode: event.languageCode,
      ),
    );
    emit(
      result.fold(
        (failure) => state.copyWith(status: StateStatus.error(failure)),
        (text) =>
            state.copyWith(status: const StateStatus.success(), text: text),
      ),
    );
  }
}
