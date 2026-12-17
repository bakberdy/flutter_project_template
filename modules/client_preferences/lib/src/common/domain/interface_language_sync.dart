import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Tells the server which interface language the user chose, as the
/// `interface_language` of `users_update_settings` (BRQ-02 R11). A contract
/// of this module kept in `common`, so the language feature does not import
/// the settings feature.
abstract interface class InterfaceLanguageSync {
  /// [languageCode] is `ru`, `kk` or `en`; null is "system default".
  /// A server that cannot be reached is a failure; callers decide what to
  /// do.
  FutureEither<Unit> push(String? languageCode);
}
