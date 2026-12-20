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
              final bloc = context.read<ThemeBloc>();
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
                            _ThemeRow(
                              title: title,
                              selected: state.themeMode == theme,
                              button:
                                  state.themeButtons[theme] ??
                                  ButtonStatus.disabled,
                              onTap: () =>
                                  bloc.add(ThemeEvent.modeChanged(theme)),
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

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.title,
    required this.selected,
    required this.button,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final ButtonStatus button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DsSettingsRow(
    title: title,
    accessory: DsSettingsAccessory.check,
    selected: selected,
    loading: button.isLoading,
    onTap: button.isEnabled ? onTap : null,
  );
}
