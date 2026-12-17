import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_document/legal_document_bloc.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_document_content.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_documents_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One version of a legal document (BRQ-14 S2.1, S2.2, A3, A4, R4).
@RoutePage()
class LegalDocumentScreen extends StatelessWidget implements AutoRouteWrapper {
  const LegalDocumentScreen({
    @PathParam() required this.documentType,
    @PathParam() required this.documentId,
    super.key,
  });

  /// Wire value of the contract's `LegalDocumentType`.
  final String documentType;
  final String documentId;

  LegalDocumentEvent _load(BuildContext context) => LegalDocumentEvent.started(
    documentType: documentType,
    documentId: documentId,
    languageCode: context.l10n.localeName,
  );

  @override
  Widget wrappedRoute(BuildContext context) {
    final load = _load(context);
    return BlocProvider(
      create: (context) => context.di<LegalDocumentBloc>()..add(load),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DsAppBar(title: context.l10n.legalDocumentTitle),
      body: SafeArea(
        child: BlocConsumer<LegalDocumentBloc, LegalDocumentState>(
          listenWhen: (previous, current) =>
              previous.failureSerial != current.failureSerial,
          listener: (context, state) {
            final failure = state.languageFailure;
            if (failure == null) return;
            DsSnackbar.show(
              context,
              message: failure.messageTextOrDefault(context),
              tone: DsSnackbarTone.error,
            );
          },
          builder: (context, state) {
            final bloc = context.read<LegalDocumentBloc>();
            final details = state.details;
            if (details == null) {
              return LegalDocumentsLoadState(
                failure: state.failure,
                retrying: state.status.isLoading,
                onRetry: () => bloc.add(_load(context)),
              );
            }
            return LegalDocumentContent(
              details: details,
              loadingLanguage: state.loadingLanguage,
              onLanguage: (translation) =>
                  bloc.add(LegalDocumentEvent.languageSelected(translation)),
              onUpcoming: (upcoming) => unawaited(
                context.router.pushPath(
                  ClientPreferencesPaths.legalDocumentOf(
                    documentType: details.document.documentType,
                    documentId: upcoming.documentId,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
