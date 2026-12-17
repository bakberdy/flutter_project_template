import 'dart:async';

import 'package:client_auth/src/common/presentation/blocs/legal_document_text_cubit.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A link to a legal document (BRQ-01 S5.1, S6.1; `Shared/Link` with the
/// external icon): opens the document in a
/// `DsBottomSheet`. The sheet shows [title] and the local [summary]
/// first and swaps in the server text (`legal_documents_get_document`,
/// summary then full text, in the interface language) once it is loaded;
/// if it cannot be loaded the local summary stays.
class LegalDocumentLink extends StatelessWidget {
  const LegalDocumentLink({
    required this.label,
    required this.title,
    required this.summary,
    required this.documentType,
    super.key,
  });

  final String label;
  final String title;
  final String summary;

  /// Wire value of the contract's `LegalDocumentType`, for example
  /// `terms_of_service`.
  final String documentType;

  @override
  Widget build(BuildContext context) => DsLink(
    label: label,
    showExternalIcon: true,
    onPressed: () => unawaited(
      showLegalDocumentSheet(
        context,
        title: title,
        summary: summary,
        documentType: documentType,
      ),
    ),
  );
}

/// Opens the legal document [documentType] in a `DsBottomSheet` (see
/// [LegalDocumentLink]).
Future<void> showLegalDocumentSheet(
  BuildContext context, {
  required String title,
  required String summary,
  required String documentType,
}) {
  final languageCode = Localizations.localeOf(context).languageCode;
  return DsBottomSheet.show<void>(
    context,
    useRootNavigator: true,
    builder: (_) => BlocProvider(
      create: (context) {
        final cubit = context.di<LegalDocumentTextCubit>();
        unawaited(
          cubit.load(type: documentType, languageCode: languageCode),
        );
        return cubit;
      },
      child: _LegalDocumentSheet(title: title, summary: summary),
    ),
  );
}

class _LegalDocumentSheet extends StatelessWidget {
  const _LegalDocumentSheet({required this.title, required this.summary});

  final String title;
  final String summary;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LegalDocumentTextCubit, LegalDocumentTextState>(
        builder: (context, state) {
          final text = state.text;
          final loadedTitle = text?.title ?? '';
          return DsBottomSheet<void>(
            title: loadedTitle.isEmpty ? title : loadedTitle,
            content: text == null
                ? summary
                : [
                    text.summary,
                    text.body,
                  ].where((part) => part.isNotEmpty).join('\n\n'),
          );
        },
      );
}
