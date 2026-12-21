import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Tells the data source which interface language the user chose. A contract
/// of this module kept in `common`, so the language feature does not import
/// the settings feature.
abstract interface class InterfaceLanguageRepository {
  /// [languageCode] is `ru`, `kk` or `en`; null is "system default".
  /// A server that cannot be reached is a failure; callers decide what to
  /// do.
  FutureEither<Unit> push(String? languageCode);
}
