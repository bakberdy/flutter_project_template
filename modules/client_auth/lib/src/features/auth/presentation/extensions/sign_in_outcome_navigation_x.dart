import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_deletion_pending_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Where a completed sign-in goes, the same for SMS and Apple / Google
/// (BRQ-01 S3.4, S4.2).
extension SignInOutcomeNavigationX on BuildContext {
  /// A signed-in account tells the app, which closes the flow once the user
  /// has loaded (`/sign-in` is a real route of the root router); a new
  /// identity opens the registration (`/sign-up`, S5), whose token waits in
  /// the holder.
  void routeSignInOutcome(SignInOutcome outcome) {
    switch (outcome) {
      case SignedIn():
        read<CoreNavigationBloc>().add(
          const CoreNavigationEvent.authenticated(),
        );
      case RegistrationRequired():
        unawaited(router.pushPath(ClientAuthPaths.signUp));
    }
  }
}

extension SignInFailureNavigationX on BuildContext {
  /// A sign-in refused for a pending deletion opens the deletion state
  /// with its date instead of an error message (BRQ-01 A19, Story 101.6,
  /// D4). Returns whether [failure] was one and was handled.
  bool openDeletionPending(Failure failure) {
    if (failure is! AccountDeletionPendingFailure) return false;
    unawaited(
      router.pushPath(
        ClientProfilePaths.deletionNoticeDue(
          dueOn: failure.dueOn?.toIso8601String(),
        ),
      ),
    );
    return true;
  }
}
