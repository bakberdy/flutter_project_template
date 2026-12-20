import 'package:client_preferences/src/features/app_theme/presentation/blocs/theme/theme_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

typedef AppThemeScopeBuilder = Widget Function(
  BuildContext context,
  ThemeMode themeMode,
  Widget? child,
);

class AppThemeScope extends StatelessWidget {
  const AppThemeScope({required this.builder, this.child, super.key});
  final AppThemeScopeBuilder builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) => BlocProvider<ThemeBloc>(
    create: (context) => context.di<ThemeBloc>(),
    child: _AppThemeScopeBody(builder: builder, child: child),
  );
}

class _AppThemeScopeBody extends StatefulWidget {
  const _AppThemeScopeBody({required this.builder, this.child});

  final AppThemeScopeBuilder builder;
  final Widget? child;

  @override
  State<_AppThemeScopeBody> createState() => _AppThemeScopeBodyState();
}

class _AppThemeScopeBodyState extends State<_AppThemeScopeBody> {
  late final ThemeBloc _themeBloc;

  @override
  void initState() {
    super.initState();
    _themeBloc = context.read<ThemeBloc>();
  }

  UserTheme _toUserTheme(Brightness brightness) =>
      brightness == Brightness.dark ? UserTheme.dark : UserTheme.light;

  @override
  Widget build(BuildContext context) => SystemBrightnessObserver(
    onInitialBrightness: (brightness) =>
        _themeBloc.add(ThemeEvent.started(_toUserTheme(brightness))),
    onBrightnessChanged: (brightness) => _themeBloc.add(
      ThemeEvent.systemRefreshed(_toUserTheme(brightness)),
    ),
    child: BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) => widget.builder(
        context,
        _toThemeMode(themeState.appliedThemeMode ?? UserTheme.system),
        widget.child,
      ),
    ),
  );

  ThemeMode _toThemeMode(UserTheme mode) {
    switch (mode) {
      case UserTheme.system:
        return ThemeMode.system;
      case UserTheme.light:
        return ThemeMode.light;
      case UserTheme.dark:
        return ThemeMode.dark;
    }
  }
}
