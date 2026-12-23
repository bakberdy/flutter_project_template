import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:mocktail/mocktail.dart';

/// The secure storage of a device, in memory, that can stop working.
class BreakableSecureStorage extends Fake implements SecureStorage {
  BreakableSecureStorage(Map<String, String> values) : values = {...values};

  /// What is on the device, also what it no longer gives out.
  final Map<String, String> values;

  /// While true every call fails.
  bool broken = false;

  /// The keys whose value cannot be deleted although the rest works.
  final Set<String> undeletable = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _failIf(broken);
    values[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    _failIf(broken);
    return values[key];
  }

  @override
  Future<bool> containsKey({required String key}) async {
    _failIf(broken);
    return values.containsKey(key);
  }

  @override
  Future<void> delete({required String key}) async {
    _failIf(broken || undeletable.contains(key));
    values.remove(key);
  }

  void _failIf(bool refused) {
    if (refused) throw PlatformException(code: 'Exception encountered');
  }
}
