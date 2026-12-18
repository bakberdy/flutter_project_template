import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:core/storage/local/local_storage.dart';
import 'package:injectable/injectable.dart';

/// What an account of the sample data is in. A [deleted] account is gone: it
/// only shows up as the owner of a number, as "Deleted user".
enum SampleAccountStatus { active, suspended, banned, deletionPending, deleted }

/// The person the sample data sources agree on. Sign-in, the profile and the
/// settings each have a sample data source in their own module, and none may
/// import another: they share this object from `core` instead, so the account
/// that signs in is the account the profile shows, the consents it gave are
/// the ones the settings list, and deleting it ends the session.
class SampleIdentity {
  SampleIdentity({
    required String userId,
    required String displayName,
    String? phone,
    bool phoneVerified = true,
    SampleAccountStatus status = SampleAccountStatus.active,
    String? restrictionReason,
    DateTime? blockedUntil,
    DateTime? deletionDueOn,
    DateTime? createdAt,
    Iterable<String> consents = const [],
  }) : _userId = userId,
       _displayName = displayName,
       _phone = phone,
       _phoneVerified = phoneVerified,
       _status = status,
       _restrictionReason = restrictionReason,
       _blockedUntil = blockedUntil,
       _deletionDueOn = deletionDueOn,
       createdAt = createdAt ?? DateTime.now() {
    grantedConsents = _ObservedSet(consents, _changed);
  }

  /// The identity [json] describes (see [toJson]).
  factory SampleIdentity.fromJson(Map<String, dynamic> json) {
    DateTime? date(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    return SampleIdentity(
      userId: json['userId'] as String,
      displayName: json['displayName'] as String,
      phone: json['phone'] as String?,
      phoneVerified: json['phoneVerified'] as bool? ?? true,
      status: SampleAccountStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => SampleAccountStatus.active,
      ),
      restrictionReason: json['restrictionReason'] as String?,
      blockedUntil: date(json['blockedUntil']),
      deletionDueOn: date(json['deletionDueOn']),
      createdAt: date(json['createdAt']),
      consents: [...(json['consents'] as List<dynamic>? ?? const [])]
          .whereType<String>(),
    );
  }

  /// Called after a field changed; [SampleWorld] saves the identity here.
  void Function()? onChanged;

  void _changed() => onChanged?.call();

  String _userId;
  String _displayName;
  String? _phone;
  bool _phoneVerified;
  SampleAccountStatus _status;
  String? _restrictionReason;
  DateTime? _blockedUntil;
  DateTime? _deletionDueOn;

  String get userId => _userId;
  set userId(String value) {
    _userId = value;
    _changed();
  }

  String get displayName => _displayName;
  set displayName(String value) {
    _displayName = value;
    _changed();
  }

  /// The verified phone number in E.164 form; null for a person who signed in
  /// with a provider and has not added one.
  String? get phone => _phone;
  set phone(String? value) {
    _phone = value;
    _changed();
  }

  bool get phoneVerified => _phoneVerified;
  set phoneVerified(bool value) {
    _phoneVerified = value;
    _changed();
  }

  SampleAccountStatus get status => _status;
  set status(SampleAccountStatus value) {
    _status = value;
    _changed();
  }

  /// Why a suspended or banned account is restricted, and until when.
  String? get restrictionReason => _restrictionReason;
  set restrictionReason(String? value) {
    _restrictionReason = value;
    _changed();
  }

  DateTime? get blockedUntil => _blockedUntil;
  set blockedUntil(DateTime? value) {
    _blockedUntil = value;
    _changed();
  }

  /// Set when the person asked to delete the account: the day it goes.
  DateTime? get deletionDueOn => _deletionDueOn;
  set deletionDueOn(DateTime? value) {
    _deletionDueOn = value;
    _changed();
  }

  final DateTime createdAt;

  /// The codes of the consents the person gave (see [SampleWorld]).
  late final Set<String> grantedConsents;

  /// The fields as JSON, for [SampleWorld] to keep on the device.
  Map<String, dynamic> toJson() => {
    'userId': _userId,
    'displayName': _displayName,
    'phone': _phone,
    'phoneVerified': _phoneVerified,
    'status': _status.name,
    'restrictionReason': _restrictionReason,
    'blockedUntil': _blockedUntil?.toUtc().toIso8601String(),
    'deletionDueOn': _deletionDueOn?.toUtc().toIso8601String(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'consents': grantedConsents.toList(),
  };
}

/// A set that reports every change.
class _ObservedSet extends SetBase<String> {
  _ObservedSet(Iterable<String> values, this._changed) : _values = {...values};

  final Set<String> _values;
  final void Function() _changed;

  @override
  bool add(String value) {
    final added = _values.add(value);
    if (added) _changed();
    return added;
  }

  @override
  bool contains(Object? element) => _values.contains(element);

  @override
  Iterator<String> get iterator => _values.iterator;

  @override
  int get length => _values.length;

  @override
  String? lookup(Object? element) => _values.lookup(element);

  @override
  bool remove(Object? value) {
    final removed = _values.remove(value);
    if (removed) _changed();
    return removed;
  }

  @override
  Set<String> toSet() => {..._values};
}

/// Holds the [SampleIdentity] that is signed in, or none. The sample data
/// sources of a module whose real data source replaced the sample one stop
/// using it; the other modules' samples carry on.
@singleton
class SampleWorld {
  /// The consent codes of the sample data.
  static const termsConsent = 'terms_of_service';
  static const privacyConsent = 'privacy_policy';
  static const updatesConsent = 'product_updates';
  static const diagnosticsConsent = 'diagnostics';

  /// Where the signed-in person is kept between runs of the app, so the
  /// sample data and the session tokens (which the device keeps) agree after a
  /// restart. Set by [restore]; without it the world lives in memory only.
  static const storageKey = 'sample_world_current';

  LocalStorage? _storage;
  SampleIdentity? _current;

  /// The signed-in person; null when signed out. Set it to sign in or out.
  /// The person is kept on the device while signed in and dropped when signed
  /// out, or when the account waits for its deletion or is gone.
  SampleIdentity? get current => _current;
  set current(SampleIdentity? person) {
    _current?.onChanged = null;
    _current = person;
    person?.onChanged = _save;
    _save();
  }

  /// Keeps the signed-in person in [storage] from now on, and signs in the
  /// person kept there by an earlier run, if any.
  Future<void> restore(LocalStorage storage) async {
    _storage = storage;
    if (_current != null) return;
    final saved = await storage.read(key: storageKey);
    if (saved == null) return;
    try {
      final person = SampleIdentity.fromJson(
        jsonDecode(saved) as Map<String, dynamic>,
      );
      if (_keeps(person)) current = person;
    } on Object {
      await storage.delete(key: storageKey);
    }
  }

  bool _keeps(SampleIdentity person) =>
      person.status != SampleAccountStatus.deletionPending &&
      person.status != SampleAccountStatus.deleted;

  void _save() {
    final storage = _storage;
    if (storage == null) return;
    final person = _current;
    unawaited(
      person == null || !_keeps(person)
          ? storage.delete(key: storageKey)
          : storage.write(key: storageKey, value: jsonEncode(person.toJson())),
    );
  }
}
