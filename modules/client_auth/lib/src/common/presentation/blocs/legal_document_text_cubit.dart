import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Loading, loaded text, or failed (the sheet then shows its title only).
class LegalDocumentTextState extends Equatable {
  const LegalDocumentTextState({this.loading = true, this.text});

  final bool loading;
  final LegalDocumentText? text;

  @override
  List<Object?> get props => [loading, text];
}

@injectable
class LegalDocumentTextCubit extends Cubit<LegalDocumentTextState> {
  LegalDocumentTextCubit(this._load) : super(const LegalDocumentTextState());

  final LoadLegalDocumentTextUseCase _load;

  Future<void> load({
    required String documentId,
    required String languageCode,
  }) async {
    final result = await _load(
      LoadLegalDocumentTextParams(
        documentId: documentId,
        languageCode: languageCode,
      ),
    );
    if (isClosed) return;
    emit(
      LegalDocumentTextState(
        loading: false,
        text: result.fold((_) => null, (text) => text),
      ),
    );
  }
}
