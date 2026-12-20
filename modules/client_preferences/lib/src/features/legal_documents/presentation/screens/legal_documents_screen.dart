import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/blocs/legal_documents/legal_documents_bloc.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_documents_content.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_documents_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The legal documents: opened from Settings, and without signing in from the
/// sign-in and registration screens.
@RoutePage()
class LegalDocumentsScreen extends StatelessWidget implements AutoRouteWrapper {
  const LegalDocumentsScreen({super.key});

  static LegalDocumentsEvent _load(BuildContext context) =>
      LegalDocumentsEvent.started(languageCode: context.l10n.localeName);

  @override
  Widget wrappedRoute(BuildContext context) {
    final load = _load(context);
    return BlocProvider(
      create: (context) => context.di<LegalDocumentsBloc>()..add(load),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: DsAppBar(title: l10n.legalDocumentsTitle),
      body: SafeArea(
        child: BlocBuilder<LegalDocumentsBloc, LegalDocumentsState>(
          builder: (context, state) {
            final list = state.list;
            if (list == null) {
              return LegalDocumentsLoadState(
                failure: switch (state.status) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.retryButton.isLoading,
                onRetry: () => context.read<LegalDocumentsBloc>().add(
                  LegalDocumentsEvent.retried(
                    languageCode: context.l10n.localeName,
                  ),
                ),
              );
            }
            if (list.documents.isEmpty) {
              return DsAnswerPage(
                status: DsAnswerPageStatus.empty,
                illustration: StatusIllustration.empty,
                title: l10n.legalEmptyTitle,
                description: l10n.legalEmptyDescription,
              );
            }
            return LegalDocumentsContent(
              list: list,
              onOpen: (document) => unawaited(
                context.router.pushPath(
                  ClientPreferencesPaths.legalDocumentOf(code: document.code),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
