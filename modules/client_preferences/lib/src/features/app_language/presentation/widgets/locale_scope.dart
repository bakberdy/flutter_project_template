import 'package:client_preferences/src/features/app_language/presentation/blocs/locale/locale_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Creates and closes the [LocaleBloc], provides it to [child] and reads the
/// system language at start, on resume and when the system locales change.
class LocaleScope extends StatelessWidget {
  const LocaleScope({required this.child, super.key});

  final Widget child;

  /// The interface language the user chose; null is "system default". The
  /// widget rebuilds when it changes.
  static String? languageOf(BuildContext context) =>
      context.select<LocaleBloc, String?>((bloc) => bloc.state.languageCode);

  @override
  Widget build(BuildContext context) => BlocProvider<LocaleBloc>(
    create: (context) => context.di<LocaleBloc>(),
    child: _LocaleReader(child: child),
  );
}

class _LocaleReader extends StatefulWidget {
  const _LocaleReader({required this.child});

  final Widget child;

  @override
  State<_LocaleReader> createState() => _LocaleReaderState();
}

class _LocaleReaderState extends State<_LocaleReader>
    with WidgetsBindingObserver {
  late final LocaleBloc _localeBloc;

  @override
  void initState() {
    super.initState();
    _localeBloc = context.read<LocaleBloc>();
    WidgetsBinding.instance.addObserver(this);
    _readLanguage();
  }

  // The app's language may have been changed in the system settings while
  // the app was open or in the background: the choice is read again.
  @override
  void didChangeLocales(List<Locale>? locales) => _readLanguage();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _readLanguage();
  }

  void _readLanguage() {
    if (_localeBloc.isClosed) return;
    _localeBloc.add(
      LocaleEvent.started(
        deviceLanguageCode:
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
