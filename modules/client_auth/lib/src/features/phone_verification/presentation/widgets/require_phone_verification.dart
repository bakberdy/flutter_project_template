import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_verification_check.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_requirement/phone_verification_requirement_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The phone requirement before an action that needs one: accounts that
/// signed in with Apple or Google verify a phone first.
///
/// [builder] draws the control that starts the action and gets the `verify`
/// callback to call from it. When the account has a verified phone,
/// [onVerified] runs at once; otherwise the verification flow opens by path
/// (`ClientAuthPaths.phoneVerification`) and [onVerified] runs once the phone
/// is verified or the account link is confirmed. When nobody is signed in (the
/// sign-in wall comes first) or the person backs out, [onNotVerified] runs.
///
/// Self-contained: it creates its own Bloc. Several widgets never share a
/// flow, but a second `verify` while this widget's flow is open is ignored.
class RequirePhoneVerification extends StatelessWidget {
  const RequirePhoneVerification({
    required this.builder,
    required this.onVerified,
    this.onNotVerified,
    super.key,
  });

  /// Builds the control of the action; call `verify` when the person asks for
  /// the action.
  final Widget Function(BuildContext context, VoidCallback verify) builder;

  /// The phone is verified: the action goes on.
  final VoidCallback onVerified;

  /// The action does not go on: nobody is signed in or the flow was closed
  /// without a verified phone.
  final VoidCallback? onNotVerified;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => context.di<PhoneVerificationRequirementBloc>(),
    child:
        BlocListener<
          PhoneVerificationRequirementBloc,
          PhoneVerificationRequirementState
        >(
          listenWhen: (previous, current) =>
              current.check != null && previous.requests != current.requests,
          listener: _onChecked,
          child: Builder(
            builder: (context) => builder(
              context,
              () => context.read<PhoneVerificationRequirementBloc>().add(
                const PhoneVerificationRequirementEvent.requested(),
              ),
            ),
          ),
        ),
  );

  void _onChecked(
    BuildContext context,
    PhoneVerificationRequirementState state,
  ) {
    switch (state.check) {
      case PhoneVerificationCheck.verified:
        onVerified();
      case PhoneVerificationCheck.signedOut || PhoneVerificationCheck.declined:
        onNotVerified?.call();
      case PhoneVerificationCheck.flowRequired:
        unawaited(_openFlow(context));
      case null:
        break;
    }
  }

  Future<void> _openFlow(BuildContext context) async {
    final bloc = context.read<PhoneVerificationRequirementBloc>();
    var verified = false;
    try {
      verified =
          await context.router.root.pushPath<bool>(
            ClientAuthPaths.phoneVerification,
          ) ??
          false;
    } on Object {
      // The push failed: not verified, the widget stays usable.
    }
    if (!bloc.isClosed) {
      bloc.add(
        PhoneVerificationRequirementEvent.flowClosed(verified: verified),
      );
    }
  }
}
