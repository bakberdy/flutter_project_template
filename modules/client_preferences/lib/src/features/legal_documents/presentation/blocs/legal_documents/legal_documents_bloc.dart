import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/usecases/load_legal_documents_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'legal_documents_bloc.freezed.dart';
part 'legal_documents_event.dart';
part 'legal_documents_state.dart';

/// The list of legal documents (BRQ-14 S2, AC5).
@injectable
class LegalDocumentsBloc
    extends Bloc<LegalDocumentsEvent, LegalDocumentsState> {
  LegalDocumentsBloc(this._load) : super(const LegalDocumentsState()) {
    on<_Started>(_onStarted, transformer: droppable());
  }

  final LoadLegalDocumentsUseCase _load;

  Future<void> _onStarted(
    _Started event,
    Emitter<LegalDocumentsState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _load(event.languageCode);
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: StateStatus.error(failure),
          failure: failure,
        ),
        (list) => state.copyWith(
          status: const StateStatus.success(),
          failure: null,
          list: list,
        ),
      ),
    );
  }
}
