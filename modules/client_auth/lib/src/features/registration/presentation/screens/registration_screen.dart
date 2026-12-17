import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The root of the registration (BRQ-01 S5), stacked over the guest shell
/// by `ClientAuthPaths.signUp`: consents, date of birth, then name,
/// interests and city, sharing one [RegistrationBloc]. The documents and
/// catalogs load in the interface language, and load again when it
/// changes during the flow.
@RoutePage()
class RegistrationScreen extends StatelessWidget implements AutoRouteWrapper {
  const RegistrationScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<RegistrationBloc>(),
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      const _LoadInInterfaceLanguage(child: AutoRouter());
}

class _LoadInInterfaceLanguage extends StatefulWidget {
  const _LoadInInterfaceLanguage({required this.child});

  final Widget child;

  @override
  State<_LoadInInterfaceLanguage> createState() =>
      _LoadInInterfaceLanguageState();
}

class _LoadInInterfaceLanguageState extends State<_LoadInInterfaceLanguage> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final languageCode = Localizations.localeOf(context).languageCode;
    if (languageCode == _languageCode) return;
    _languageCode = languageCode;
    context.read<RegistrationBloc>().add(
      RegistrationEvent.started(languageCode: languageCode),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
