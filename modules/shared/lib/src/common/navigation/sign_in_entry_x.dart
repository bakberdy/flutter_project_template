import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/common/navigation/paths/client_auth_paths.dart';

/// What a guest asked for on a registration wall or the ⊕ action.
enum SignInMode {
  /// «Зарегистрироваться».
  register,

  /// «Уже есть аккаунт? Войти» and ⊕.
  signIn,
}

extension SignInEntryX on BuildContext {
  /// Opens the sign-in flow over the current screen; only the primitive
  /// [mode] goes in the path.
  ///
  /// A pending intent cannot travel in a path: a wall saves it first (its
  /// own Bloc calls `SavePendingIntentUseCase`) and opens the flow when the
  /// save is done.
  void startSignIn({SignInMode mode = SignInMode.signIn}) =>
      unawaited(router.pushPath(ClientAuthPaths.signInWith(mode: mode.name)));
}
