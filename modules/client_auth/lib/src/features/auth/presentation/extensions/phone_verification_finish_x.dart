import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Ends the phone verification, which the client app pushed on its root
/// router and awaits.
extension PhoneVerificationFinishX on BuildContext {
  /// Closes the flow with [verified]; a verified phone (or a confirmed
  /// link) reloads the current user first.
  void finishPhoneVerification({required bool verified}) {
    if (verified) {
      read<CoreNavigationBloc>().add(const CoreNavigationEvent.refreshUser());
    }
    router.root.pop<bool>(verified);
  }
}
