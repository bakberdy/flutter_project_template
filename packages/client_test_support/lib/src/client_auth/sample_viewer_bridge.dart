// The sample accounts live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';

/// Keeps the signed-in account of `SampleAccounts` and the viewer of the
/// environment in step: the viewer is what the environment, the profile data
/// source and the tests set; the sample accounts follow it and write back
/// what a sign-in, a registration or a phone verification changes.
class SampleViewerBridge {
  SampleViewerBridge(this._session, this.accounts) {
    accounts
      ..currentReader = _read
      ..onCurrentChanged = _write;
  }

  final ClientViewerSession _session;
  final SampleAccounts accounts;

  ClientViewer? _lastViewer;
  SampleAccount? _lastAccount;

  SampleAccount? _read() {
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) return null;
    if (viewer == _lastViewer) return _lastAccount;
    return _remember(viewer, accountOf(viewer));
  }

  void _write(SampleAccount? account) {
    if (account == null) {
      _session.viewer = ClientViewer.guest;
      _lastViewer = null;
      _lastAccount = null;
      return;
    }
    _remember(viewerOf(account), account);
    _session.viewer = _lastViewer ?? ClientViewer.guest;
  }

  SampleAccount _remember(ClientViewer viewer, SampleAccount account) {
    _lastViewer = viewer;
    _lastAccount = account;
    return account;
  }

  /// The account a viewer stands for.
  static SampleAccount accountOf(ClientViewer viewer) => SampleAccount(
    userId: viewer.userId ?? 'user-1',
    status: switch (viewer.status) {
      ClientAccountStatus.active => SampleAccountStatus.active,
      ClientAccountStatus.suspended => SampleAccountStatus.suspended,
      ClientAccountStatus.banned => SampleAccountStatus.banned,
      ClientAccountStatus.deletionPending =>
        SampleAccountStatus.deletionPending,
      ClientAccountStatus.deleted => SampleAccountStatus.deleted,
    },
    phoneVerified: viewer.phoneVerified,
    restrictionReason: viewer.restrictionReason,
    blockedUntil: viewer.blockedUntil,
    deletionDueOn: viewer.deletionDueOn,
  );

  /// The viewer an account stands for.
  static ClientViewer viewerOf(SampleAccount account) => ClientViewer.signedIn(
    userId: account.userId,
    status: switch (account.status) {
      SampleAccountStatus.active => ClientAccountStatus.active,
      SampleAccountStatus.suspended => ClientAccountStatus.suspended,
      SampleAccountStatus.banned => ClientAccountStatus.banned,
      SampleAccountStatus.deletionPending =>
        ClientAccountStatus.deletionPending,
      SampleAccountStatus.deleted => ClientAccountStatus.deleted,
    },
    phoneVerified: account.phoneVerified,
    restrictionReason: account.restrictionReason,
    blockedUntil: account.blockedUntil,
    deletionDueOn: account.deletionDueOn,
  );
}

/// Seeding accounts from a viewer, for tests.
extension SampleAccountsSeeding on SampleAccounts {
  /// An account that owns [phone]: [viewer] is who signs in (a signed-in
  /// viewer for an active account, [ClientViewer.suspended],
  /// [ClientViewer.banned] or [ClientViewer.deletionPending]). With
  /// [consentRequired] the sign-in reports a new consent version.
  void seedAccount(
    String phone, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    bool consentRequired = false,
  }) => seedPhone(
    phone,
    SampleViewerBridge.accountOf(viewer)..consentRequired = consentRequired,
  );

  /// Makes the identity of [provider] a linked one: it signs in [viewer].
  void linkProvider(
    IdentityProvider provider, {
    ClientViewer viewer = const ClientViewer.signedIn(),
  }) => seedProvider(
    provider == IdentityProvider.apple
        ? SampleProvider.apple
        : SampleProvider.google,
    SampleViewerBridge.accountOf(viewer),
  );
}

/// Giving a number to another account, for the phone-verification tests.
extension SampleOwnedPhoneSeeding on SampleAccounts {
  /// A number that belongs to another account, called [displayName] (or
  /// "deleted", when [isDeleted]).
  void seedOwnedPhone(
    String phone, {
    String displayName = 'Alex',
    bool isDeleted = false,
  }) => seedPhone(
    phone,
    SampleAccount(
      userId: 'user-other',
      displayName: displayName,
      status: isDeleted
          ? SampleAccountStatus.deleted
          : SampleAccountStatus.active,
    ),
  );
}
