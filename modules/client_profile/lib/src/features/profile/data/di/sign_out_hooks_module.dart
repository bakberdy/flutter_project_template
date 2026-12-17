import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one [SignOutHooks] of the app: other modules add their hooks, the
/// sign-out of this module runs them (Story 110.2).
@module
abstract class SignOutHooksModule {
  @lazySingleton
  SignOutHooks signOutHooks() => SignOutHooks();
}
