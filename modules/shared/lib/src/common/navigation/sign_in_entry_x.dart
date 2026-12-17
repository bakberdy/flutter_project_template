import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/src/common/navigation/paths/client_auth_paths.dart';
import 'package:shared/src/common/navigation/pending_intent.dart';
import 'package:shared/src/common/navigation/pending_intent_writer.dart';

/// What a guest asked for on a registration wall or the ⊕ action.
enum SignInMode {
  /// «Зарегистрироваться».
  register,

  /// «Уже есть аккаунт? Войти» and ⊕.
  signIn,
}

extension SignInEntryX on BuildContext {
  /// Opens the sign-in flow over the current screen (BRQ-01 R18, AC22).
  ///
  /// With an [intent] it is written to the [PendingIntentWriter] first and
  /// resumed after sign-in or registration; only the primitive [mode] goes in
  /// the path.
  Future<void> startSignIn({
    PendingIntent? intent,
    SignInMode mode = SignInMode.signIn,
  }) async {
    final router = this.router;
    if (intent != null) {
      await RepositoryProvider.of<PendingIntentWriter>(this).write(intent);
    }
    unawaited(router.pushPath(ClientAuthPaths.signInWith(mode: mode.name)));
  }
}
