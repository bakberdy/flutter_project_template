import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/config/router/client_preferences_router.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/widgets/settings_content.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Settings: the interface language and appearance, the notification
/// settings, the legal documents and, for a signed-in user, the consents as
/// checkboxes.
@RoutePage()
class SettingsScreen extends StatelessWidget implements AutoRouteWrapper {
  const SettingsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    // Without a user there are no consents to load.
    final load = _isSignedIn(context)
        ? SettingsEvent.started(languageCode: context.l10n.localeName)
        : null;
    return BlocProvider(
      create: (context) {
        final bloc = context.di<SettingsBloc>();
        if (load != null) bloc.add(load);
        return bloc;
      },
      child: this,
    );
  }

  static bool _isSignedIn(BuildContext context) =>
      context.read<CurrentUserReader>().userId != null;

  @override
  Widget build(BuildContext context) {
    final signedIn = _isSignedIn(context);
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.saveFailure;
        if (failure == null) return;
        DsSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: DsSnackbarTone.error,
        );
      },
      child: Scaffold(
        appBar: DsAppBar(title: context.l10n.settingsTitle),
        body: SafeArea(
          // The consent texts come in the interface language: they are read
          // again when it changes.
          child: InterfaceLanguageListener(
            onChanged: (context, languageCode) {
              if (!signedIn) return;
              context.read<SettingsBloc>().add(
                SettingsEvent.started(languageCode: languageCode),
              );
            },
            child: SettingsContent(
              signedIn: signedIn,
              languageName: _languageName(
                context,
                context.select<LocaleBloc, String?>(
                  (bloc) => bloc.state.languageCode,
                ),
              ),
              onLanguageTap: () => unawaited(
                context.router.push(const UserPreferencesLocaleRoute()),
              ),
              onAppearanceTap: () => unawaited(
                context.router.push(const UserPreferencesAppearanceRoute()),
              ),
              onNotificationsTap: () => unawaited(
                context.router.pushPath(ClientNotificationsPaths.settings),
              ),
              onDocuments: () => unawaited(
                context.router.pushPath(ClientPreferencesPaths.legalDocuments),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _languageName(BuildContext context, String? code) {
    final l10n = context.l10n;
    if (code == ClientPreferencesConstants.kazakh.languageCode) {
      return l10n.languageKazakhNative;
    }
    if (code == ClientPreferencesConstants.russian.languageCode) {
      return l10n.languageRussianNative;
    }
    if (code == ClientPreferencesConstants.english.languageCode) {
      return l10n.languageEnglishNative;
    }
    return l10n.languageSystemDefault;
  }
}
