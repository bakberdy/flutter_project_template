import 'package:injectable/injectable.dart';

/// Whether a build has Google services: the `SERVICES` define, `gms` or
/// `no-gms`, read by `Env.services`.
///
/// An Android build exists both ways (the `SERVICES` flavor dimension of the
/// Gradle build); an iOS build is always [gms]. Its [name] is the injectable
/// environment of the app's dependency injection, so an implementation that
/// needs Google services is registered with [gmsServices] and its stand-in
/// with [noGmsServices].
enum MobileServices {
  /// Google services: Firebase Cloud Messaging, Google sign-in.
  gms('gms'),

  /// No Google services: nothing of Google's is called or shipped.
  noGms('no-gms');

  const MobileServices(this.key);

  /// The value of the `SERVICES` define.
  final String key;

  /// The value whose [key] is [value], or null when none has it.
  static MobileServices? tryParse(String value) {
    for (final services in values) {
      if (services.key == value) return services;
    }
    return null;
  }

  /// The value whose [key] is [value]; throws a [StateError] that says what
  /// to pass when [value] is empty or unknown.
  static MobileServices parse(String value) =>
      tryParse(value) ??
      (throw StateError(
        'SERVICES is ${value.isEmpty ? 'not set' : '"$value"'}. Pass '
        '--dart-define=SERVICES=gms or --dart-define=SERVICES=no-gms (iOS '
        'builds are always gms).',
      ));
}

/// The injectable environment of an implementation that needs Google
/// services (`@gmsServices`).
const gmsServices = Environment('gms');

/// The injectable environment of the stand-in a build without Google
/// services registers instead (`@noGmsServices`).
const noGmsServices = Environment('noGms');
