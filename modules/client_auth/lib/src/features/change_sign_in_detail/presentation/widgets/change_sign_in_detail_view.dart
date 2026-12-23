import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/blocs/change_sign_in_detail/change_sign_in_detail_bloc.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/extensions/change_sign_in_detail_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What happens in the browser, the address of the account to sign in with
/// there, and the button that opens it. The browser never opens by itself: a
/// link that leads here changes nothing.
class ChangeSignInDetailView extends StatefulWidget {
  const ChangeSignInDetailView({
    required this.detail,
    required this.title,
    required this.explanation,
    required this.addressHeader,
    required this.onReturned,
    super.key,
  });

  final SignInDetail detail;
  final String title;

  /// One paragraph each.
  final List<String> explanation;

  /// What the e-mail address of the account is called here.
  final String addressHeader;

  /// The browser is closed again; `changed` when the page reported the change.
  /// A failure is already shown.
  final void Function({required bool changed}) onReturned;

  @override
  State<ChangeSignInDetailView> createState() => _ChangeSignInDetailViewState();
}

class _ChangeSignInDetailViewState extends State<ChangeSignInDetailView> {
  @override
  void initState() {
    super.initState();
    // The page names the account to sign in with, and staff may have changed
    // its address since the user was loaded.
    context.read<NavigationBloc>().add(
      const NavigationEvent.userRefreshRequested(),
    );
  }

  void _onReturned(BuildContext context, ChangeSignInDetailState state) {
    final status = state.status;
    if (status is ErrorStateStatus) {
      DsSnackbar.show(
        context,
        message: status.failure.changeSignInDetailMessage(context),
        tone: DsSnackbarTone.error,
      );
    }
    widget.onReturned(changed: status.isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final address = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.email,
    );
    return BlocConsumer<ChangeSignInDetailBloc, ChangeSignInDetailState>(
      listenWhen: (previous, current) =>
          previous.status.isLoading && !current.status.isLoading,
      listener: _onReturned,
      builder: (context, state) => Scaffold(
        appBar: DsAppBar(title: widget.title),
        bottomNavigationBar: DsBottomActionBar(
          primary: DsBottomAction(
            label: context.l10n.authChangeContinue,
            loading: state.continueButton.isLoading,
            onPressed: state.continueButton.isEnabled
                ? () => context.read<ChangeSignInDetailBloc>().add(
                    ChangeSignInDetailEvent.requested(
                      widget.detail,
                      userId: context.read<UserBloc>().state.user?.id,
                    ),
                  )
                : null,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.spacing16),
            child: DsContentWidth.form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing16,
                children: [
                  for (final paragraph in widget.explanation)
                    Text(
                      paragraph,
                      style: context.dsText.bodyLarge?.copyWith(
                        color: context.dsColors.onSurface,
                      ),
                    ),
                  if (address != null && address.isNotEmpty)
                    DsListGroup(
                      header: widget.addressHeader,
                      children: [
                        DsSettingsRow(
                          title: address,
                          accessory: DsSettingsAccessory.none,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
