import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/common/domain/failures/link_token_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/extensions/phone_verification_finish_x.dart';
import 'package:client_auth/src/features/account_link/presentation/blocs/phone_verification_link/phone_verification_link_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The number belongs to another account: confirm linking this sign-in
/// to it. Confirm signs in to that
/// account and ends the flow as verified; Cancel ends it unverified. An
/// expired link starts the verification again; a refused link ends it.
@RoutePage()
class PhoneVerificationLinkScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const PhoneVerificationLinkScreen({required this.link, super.key});

  final PhoneLinkRequired link;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<PhoneVerificationLinkBloc>(param1: link),
    child: this,
  );

  void _onStateChanged(BuildContext context, PhoneVerificationLinkState state) {
    switch (state.status) {
      case SuccessStateStatus():
        context.finishPhoneVerification(verified: true);
      case ErrorStateStatus(:final failure):
        if (failure is PhoneAlreadyVerifiedFailure) {
          // The account owns this number already: verified.
          context.finishPhoneVerification(verified: true);
          return;
        }
        DsSnackbar.show(
          context,
          message: failure.authMessage(context),
          tone: DsSnackbarTone.error,
        );
        switch (failure) {
          case LinkTokenInvalidFailure():
            context.router.popUntilRoot();
          case AccountLinkNotAllowedFailure():
            context.finishPhoneVerification(verified: false);
          default:
            break;
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final account = link.existingAccount;
    final name = account.isDeleted
        ? l10n.phoneVerificationLinkDeletedAccount
        : account.displayName;
    return BlocConsumer<PhoneVerificationLinkBloc, PhoneVerificationLinkState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        return Scaffold(
          appBar: DsAppBar(title: l10n.phoneVerificationLinkTitle),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DsSpacing.spacing16),
              child: DsContentWidth.form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpacing.spacing16,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.phoneVerificationLinkHeadline,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      l10n.phoneVerificationLinkDescription(name),
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      spacing: DsSpacing.spacing12,
                      children: [
                        DsAvatar(
                          image: resolveMediaImage(
                            account.isDeleted ? null : account.avatarUrl,
                            baseUrl: Env.api.url,
                            maxWidth: mediaDecodeSize(
                              context,
                              DsAvatarSize.medium.dimension,
                            ),
                          ),
                          name: name,
                          excludeFromSemantics: true,
                        ),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    DsButton(
                      label: l10n.phoneVerificationLinkConfirm,
                      loading: state.confirmButton.isLoading,
                      onPressed: state.confirmButton.isEnabled
                          ? () => context.read<PhoneVerificationLinkBloc>().add(
                              const PhoneVerificationLinkEvent.confirmed(),
                            )
                          : null,
                    ),
                    DsButton(
                      label: l10n.phoneVerificationLinkCancel,
                      type: DsButtonType.text,
                      onPressed: state.cancelButton.isEnabled
                          ? () =>
                                context.finishPhoneVerification(verified: false)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
