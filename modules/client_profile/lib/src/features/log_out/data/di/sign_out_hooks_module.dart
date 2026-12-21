import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one [SignOutHooks] of the app: other modules add their hooks, the
/// sign-out of this module runs them.
@module
abstract class SignOutHooksModule {
  @lazySingleton
  SignOutHooks signOutHooks() => SignOutHooks();
}
