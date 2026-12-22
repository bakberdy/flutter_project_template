import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/blocs/change_sign_in_detail/change_sign_in_detail_bloc.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/widgets/change_sign_in_detail_view.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Change password": the old and the new one are typed on the provider's
/// page, never in the app. Closes once the password is changed.
@RoutePage()
class ChangePasswordScreen extends StatelessWidget implements AutoRouteWrapper {
  const ChangePasswordScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<ChangeSignInDetailBloc>(),
    child: this,
  );

  void _onReturned(BuildContext context, {required bool changed}) {
    if (!changed) return;
    DsSnackbar.show(
      context,
      message: context.l10n.authChangePasswordDone,
      tone: DsSnackbarTone.success,
    );
    // The session may have ended while the browser was open: its prompt lies
    // above this page then, and stays.
    if (ModalRoute.of(context)?.isCurrent ?? false) context.router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChangeSignInDetailView(
      detail: SignInDetail.password,
      title: l10n.authChangePasswordTitle,
      explanation: [l10n.authChangePasswordDescription],
      addressHeader: l10n.authChangePasswordAccount,
      onReturned: ({required changed}) =>
          _onReturned(context, changed: changed),
    );
  }
}
