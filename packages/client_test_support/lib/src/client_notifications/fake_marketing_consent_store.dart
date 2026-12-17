import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shared/shared.dart';

/// Consent C5 "Recommendations and news" (BRQ-10 S2, R3, A8), faked at the
/// `MarketingConsentStore` contract of `shared`.
///
/// The consent store belongs to `client_preferences` and its data source
/// (`/v1/users/me/consents`) has no fake yet. Until it has, a notification
/// settings test that needs C5 seeded installs this one into the started
/// container with `installFakeMarketingConsent`, BEFORE the screen is
/// pumped (the use case that reads it resolves the store when it first
/// runs). It plays the server's rules: off by default (AC6), only a
/// signed-in viewer is let in, and a change is recorded (AC7).
class FakeMarketingConsentStore implements MarketingConsentStore {
  FakeMarketingConsentStore(
    this._session, {
    this.granted = false,
    this.maxPerWeek = 2,
    this.resetForNewText = false,
  });

  final ClientViewerSession _session;

  /// The consent now.
  bool granted;

  /// The 7-day limit (BRQ-10 R3).
  int maxPerWeek;

  /// The text changed materially and the consent was withdrawn (A8).
  bool resetForNewText;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const readOp = 'marketing_consent.read';
  static const recordOp = 'marketing_consent.record';

  /// Every change recorded, oldest first (the `granted` of each call).
  final List<bool> recorded = [];

  MarketingConsent get _consent => MarketingConsent(
    granted: granted,
    maxPerWeek: maxPerWeek,
    resetForNewText: resetForNewText,
  );

  Future<Failure?> _enter(String op) async {
    try {
      await FakeCallControl.instance.enter(op);
    } on DioException catch (error) {
      return error.toFailure(source: 'FakeMarketingConsentStore.$op');
    }
    if (_session.viewer.isSignedIn) return null;
    return const UnauthorizedFailure(source: 'FakeMarketingConsentStore');
  }

  @override
  FutureEither<MarketingConsent> read() async {
    final failure = await _enter(readOp);
    return failure == null ? Right(_consent) : Left(failure);
  }

  @override
  FutureEither<MarketingConsent> record({required bool granted}) async {
    final failure = await _enter(recordOp);
    if (failure != null) return Left(failure);
    this.granted = granted;
    resetForNewText = false;
    recorded.add(granted);
    return Right(_consent);
  }
}
