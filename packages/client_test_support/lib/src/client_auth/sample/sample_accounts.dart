import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';

/// One account the sample data sources know. The person behind it is a
/// [SampleIdentity] of `core`, shared with the profile and the settings of the
/// sample data, so a name changed there shows here at the next sign-in.
class SampleAccount {
  SampleAccount({
    required String userId,
    String displayName = 'Sample User',
    SampleAccountStatus status = SampleAccountStatus.active,
    bool phoneVerified = true,
    this.consentRequired = false,
    String? restrictionReason,
    DateTime? blockedUntil,
    DateTime? deletionDueOn,
    String? phone,
  }) : identity = SampleIdentity(
         userId: userId,
         displayName: displayName,
         phone: phone,
         phoneVerified: phoneVerified,
         status: status,
         restrictionReason: restrictionReason,
         blockedUntil: blockedUntil,
         deletionDueOn: deletionDueOn,
         consents: const [SampleWorld.termsConsent, SampleWorld.privacyConsent],
       );

  /// The account of a person kept on the device by an earlier run.
  SampleAccount.restored(this.identity) : consentRequired = false;

  /// The person this account signs in as.
  final SampleIdentity identity;

  /// The next sign-in reports a new consent version.
  bool consentRequired;

  String get userId => identity.userId;

  String get displayName => identity.displayName;
  set displayName(String value) => identity.displayName = value;

  bool get phoneVerified => identity.phoneVerified;
  set phoneVerified(bool value) => identity.phoneVerified = value;

  SampleAccountStatus get status => identity.status;
  set status(SampleAccountStatus value) => identity.status = value;

  String? get restrictionReason => identity.restrictionReason;
  DateTime? get blockedUntil => identity.blockedUntil;
  DateTime? get deletionDueOn => identity.deletionDueOn;
}

/// The third-party identities of the sample data.
enum SampleProvider { apple, google }

/// The accounts, registration tokens and the signed-in account the sample
/// data sources of the module share. The state is private to the module and
/// lives in memory only.
///
/// Special accounts, found by their phone number:
///
/// | number          | what happens                                        |
/// | --------------- | --------------------------------------------------- |
/// | [activePhone]   | signs in to an active account                       |
/// | [consentPhone]  | signs in; a new consent version is reported         |
/// | [suspendedPhone]| signs in to an account suspended for seven days     |
/// | [bannedPhone]   | signs in to a blocked account                       |
/// | [deletionPhone] | refused: the account is waiting for its deletion    |
/// | [expiredPhone]  | the code that is sent has already expired           |
/// | [undeliverablePhone] | the SMS cannot be delivered                    |
/// | [ownedPhone]    | owned by another account: verifying it offers a link|
///
/// Any other valid number (E.164) has no account: it registers first and
/// signs in afterwards. A sign-in with Apple or Google behaves the same for
/// a new identity; [seedProvider] gives one an account.
class SampleAccounts {
  SampleAccounts(this._world);

  final SampleWorld _world;

  static const activePhone = '+15550000100';
  static const consentPhone = '+15550000101';
  static const suspendedPhone = '+15550000102';
  static const bannedPhone = '+15550000103';
  static const deletionPhone = '+15550000104';
  static const expiredPhone = '+15550000105';
  static const undeliverablePhone = '+15550000106';
  static const ownedPhone = '+15550000107';

  final Map<String, SampleAccount> _byPhone = {};
  final Map<SampleProvider, SampleAccount> _byProvider = {};
  final Map<String, _Identity> _tokens = {};
  final Set<String> _usedTokens = {};
  int _registrations = 0;

  SampleAccount? _current;

  /// Answers [current] instead of the account held here, when set. A test
  /// that keeps the signed-in person elsewhere reads it from there.
  SampleAccount? Function()? currentReader;

  /// Called when [current] or a field of it changes, with the new value. A
  /// test that keeps the signed-in person elsewhere follows it here.
  void Function(SampleAccount? account)? onCurrentChanged;

  /// The account the person is signed in to; null when signed out.
  SampleAccount? get current {
    final reader = currentReader?.call();
    if (reader != null) return reader;
    final person = _world.current;
    if (_current == null && person != null) {
      // The world kept the person from an earlier run of the app.
      final account = SampleAccount.restored(person);
      final phone = person.phone;
      if (phone != null) _byPhone[phone] = account;
      _current = account;
    }
    return _current;
  }

  /// The registration tokens handed out, oldest first.
  List<String> get issuedTokens => List.unmodifiable(_tokens.keys);

  /// The registrations completed, oldest first.
  final List<SampleAccount> registered = [];

  void signIn(SampleAccount? account) {
    _current = account;
    _world.current = account?.identity;
    onCurrentChanged?.call(account);
  }

  /// Tells [onCurrentChanged] that a field of [current] changed.
  void currentChanged() => onCurrentChanged?.call(current);

  /// The account of [phone]: a special number, a registered one, or null.
  SampleAccount? accountOfPhone(String phone) {
    final known = _byPhone[phone];
    if (known != null) return known;
    final now = clock.now();
    return switch (phone) {
      activePhone => _byPhone[phone] = SampleAccount(
        userId: 'user-active',
        phone: phone,
      ),
      consentPhone => _byPhone[phone] = SampleAccount(
        userId: 'user-consent',
        phone: phone,
        consentRequired: true,
      ),
      suspendedPhone => _byPhone[phone] = SampleAccount(
        userId: 'user-suspended',
        phone: phone,
        status: SampleAccountStatus.suspended,
        restrictionReason: 'Rules violation',
        blockedUntil: now.add(const Duration(days: 7)),
      ),
      bannedPhone => _byPhone[phone] = SampleAccount(
        userId: 'user-banned',
        phone: phone,
        status: SampleAccountStatus.banned,
        restrictionReason: 'Rules violation',
      ),
      deletionPhone => _byPhone[phone] = SampleAccount(
        userId: 'user-deletion',
        phone: phone,
        status: SampleAccountStatus.deletionPending,
        deletionDueOn: now.add(const Duration(days: 14)),
      ),
      ownedPhone => _byPhone[phone] = SampleAccount(
        userId: 'user-owner',
        phone: phone,
        displayName: 'Alex',
      ),
      _ => null,
    };
  }

  /// Gives [phone] an account.
  void seedPhone(String phone, SampleAccount account) =>
      _byPhone[phone] = account;

  SampleAccount? accountOfProvider(SampleProvider provider) =>
      _byProvider[provider];

  /// Gives the identity of [provider] an account.
  void seedProvider(SampleProvider provider, SampleAccount account) =>
      _byProvider[provider] = account;

  /// A registration token for the verified identity: a phone number, or a
  /// provider.
  String issueToken({String? phone, SampleProvider? provider}) {
    _registrations += 1;
    final token = 'registration-token-$_registrations';
    _tokens[token] = _Identity(phone: phone, provider: provider);
    return token;
  }

  /// Makes every token handed out so far unusable, as if each had been
  /// redeemed already.
  void revokeTokens() => _usedTokens.addAll(_tokens.keys);

  /// Whether [token] was issued and not used yet.
  bool isUsable(String token) =>
      _tokens.containsKey(token) && !_usedTokens.contains(token);

  /// Creates the account of the identity [token] proved and uses the token.
  SampleAccount register(String token, String displayName) {
    final identity = _tokens[token] ?? const _Identity();
    _usedTokens.add(token);
    final account = SampleAccount(
      userId: 'user-new-$_registrations',
      displayName: displayName,
      phoneVerified: identity.phone != null,
      phone: identity.phone,
    );
    final phone = identity.phone;
    final provider = identity.provider;
    if (phone != null) _byPhone[phone] = account;
    if (provider != null) _byProvider[provider] = account;
    registered.add(account);
    return account;
  }
}

class _Identity {
  const _Identity({this.phone, this.provider});

  final String? phone;
  final SampleProvider? provider;
}
