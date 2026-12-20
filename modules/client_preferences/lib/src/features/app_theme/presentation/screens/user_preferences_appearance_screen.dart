import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/app_theme/presentation/blocs/theme/theme_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class UserPreferencesAppearanceScreen extends StatelessWidget
    with UiFailureHandlerMixin {
  const UserPreferencesAppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedThemeMode = context.select<ThemeBloc, UserTheme?>(
      (bloc) => bloc.state.themeMode,
    );

    return BlocListener<ThemeBloc, ThemeState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status case ErrorStateStatus(:final failure)) {
          await handleFailure(failure, context);
        }
      },
      child: Scaffold(
        appBar: DsAppBar(title: context.l10n.appearanceTitle),
        body: SafeArea(
          child: BlocBuilder<ThemeBloc, ThemeState>(
            // The selected row and every row while a change runs take no
            // taps, so a request is never repeated or raced.
            builder: (context, state) {
              final loadingTheme = state.status.isLoading
                  ? state.themeMode
                  : null;
              return ListView(
                children: [
                  DsListView(
                    groups: [
                      DsListGroup(
                        children: [
                          for (final (theme, title) in [
                            (UserTheme.system, context.l10n.themeSystem),
                            (UserTheme.light, context.l10n.themeLight),
                            (UserTheme.dark, context.l10n.themeDark),
                          ])
                            DsSettingsRow(
                              title: title,
                              accessory: DsSettingsAccessory.check,
                              selected: selectedThemeMode == theme,
                              loading: loadingTheme == theme,
                              onTap:
                                  selectedThemeMode == theme ||
                                      state.status.isLoading
                                  ? null
                                  : () => context.read<ThemeBloc>().add(
                                      ThemeEvent.modeChanged(theme),
                                    ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
