import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/blocs/change_sign_in_detail/change_sign_in_detail_bloc.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/widgets/change_sign_in_detail_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Change e-mail address": the new one is typed on the provider's page and
/// counts once the link sent to it is opened.
///
/// That page does not lead back to the app: the person closes the browser and
/// opens the link later, in any browser. So this page stays open with the
/// address that counts, and loads the user again when the browser closes and
/// whenever the person comes back to the app.
@RoutePage()
class ChangeEmailScreen extends StatefulWidget implements AutoRouteWrapper {
  const ChangeEmailScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<ChangeSignInDetailBloc>(),
    child: this,
  );

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reloadUser();
  }

  /// Only while this page is the one on screen. Below the prompt of an ended
  /// session and below the sign-in that follows it, the app has no tokens: a
  /// reload would find a guest there and leave the tab the person came from.
  void _reloadUser() {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    context.read<NavigationBloc>().add(
      const NavigationEvent.userRefreshRequested(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChangeSignInDetailView(
      detail: SignInDetail.email,
      title: l10n.authChangeEmailTitle,
      explanation: [
        l10n.authChangeEmailDescription,
        l10n.authChangeEmailConfirmation,
      ],
      addressHeader: l10n.authChangeEmailCurrent,
      onReturned: ({required changed}) => _reloadUser(),
    );
  }
}
