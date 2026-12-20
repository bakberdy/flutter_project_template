import 'dart:async';

import 'package:client_auth/src/common/presentation/blocs/legal_document_text/legal_document_text_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A link to a consent document: opens it in a `DsBottomSheet` that shows
/// [title] while the text of the document loads, and the summary and the full
/// text in the interface language once it has.
class LegalDocumentLink extends StatelessWidget {
  const LegalDocumentLink({
    required this.label,
    required this.title,
    required this.documentId,
    super.key,
  });

  final String label;
  final String title;

  /// The id of the consent the document belongs to.
  final String documentId;

  @override
  Widget build(BuildContext context) => DsLink(
    label: label,
    showExternalIcon: true,
    onPressed: () => unawaited(
      showLegalDocumentSheet(context, title: title, documentId: documentId),
    ),
  );
}

/// Opens the document [documentId] in a `DsBottomSheet` (see
/// [LegalDocumentLink]).
Future<void> showLegalDocumentSheet(
  BuildContext context, {
  required String title,
  required String documentId,
}) {
  final languageCode = Localizations.localeOf(context).languageCode;
  return DsBottomSheet.show<void>(
    context,
    useRootNavigator: true,
    builder: (_) => BlocProvider(
      create: (context) => context.di<LegalDocumentTextBloc>()
        ..add(
          LegalDocumentTextEvent.started(
            documentId: documentId,
            languageCode: languageCode,
          ),
        ),
      child: _LegalDocumentSheet(title: title),
    ),
  );
}

class _LegalDocumentSheet extends StatelessWidget {
  const _LegalDocumentSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LegalDocumentTextBloc, LegalDocumentTextState>(
        builder: (context, state) {
          final text = state.text;
          final loadedTitle = text?.title ?? '';
          return DsBottomSheet<void>(
            title: loadedTitle.isEmpty ? title : loadedTitle,
            content: text == null
                ? ''
                : [
                    text.summary,
                    text.body,
                  ].where((part) => part.isNotEmpty).join('\n\n'),
          );
        },
      );
}
