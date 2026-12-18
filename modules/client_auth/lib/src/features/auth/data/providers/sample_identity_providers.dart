/// Which identity providers the app uses.
///
/// The build define `SAMPLE_IDENTITY_PROVIDERS` chooses: `simulated` (the
/// default) answers Apple and Google sign-in with made-up credentials, so
/// the sign-in works without an Apple ID, a Google account or client ids;
/// `real` uses the Apple and Google SDKs, for example
/// `--dart-define=SAMPLE_IDENTITY_PROVIDERS=real`.
abstract final class SampleIdentityProviders {
  static const _mode = String.fromEnvironment(
    'SAMPLE_IDENTITY_PROVIDERS',
    defaultValue: 'simulated',
  );

  static const simulated = _mode != 'real';
}
