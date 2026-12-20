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

/// One legal document, in the interface language or another supported one.
@RoutePage()
class LegalDocumentScreen extends StatelessWidget implements AutoRouteWrapper {
  const LegalDocumentScreen({
    @PathParam() required this.code,
    super.key,
  });

  /// The code of the document in the data source.
  final String code;

  LegalDocumentEvent _load(BuildContext context) => LegalDocumentEvent.started(
    code: code,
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
                failure: switch (state.status) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.retryButton.isLoading,
                onRetry: () => bloc.add(
                  LegalDocumentEvent.retried(
                    code: code,
                    languageCode: context.l10n.localeName,
                  ),
                ),
              );
            }
            return LegalDocumentContent(
              details: details,
              loadingLanguage: state.loadingLanguage,
              onLanguage: (languageCode) =>
                  bloc.add(LegalDocumentEvent.languageSelected(languageCode)),
            );
          },
        ),
      ),
    );
  }
}
