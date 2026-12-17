import 'dart:math';

import 'package:core/api/client/api_request_headers_provider.dart';
import 'package:core/shared/services/device_info_service.dart';
import 'package:core/storage/secure/secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker/talker.dart';

/// The client headers of the `/v1` contract, sent on every request:
/// `X-Client-Instance`, `X-Client-Platform` and `X-App-Version`.
///
/// The instance value is random, created once per install and kept in
/// secure storage; it is only a rate-limit key (BRQ-01 R3, R8) and carries
/// no device or hardware identifier. Register it with
/// `ApiClientFactory.registerHeadersProvider`.
@lazySingleton
class ClientHeadersProvider implements ApiRequestHeadersProvider {
  ClientHeadersProvider(
    this._secureStorage,
    this._deviceInfoService,
    this._talker,
  );

  static const instanceHeader = 'X-Client-Instance';
  static const platformHeader = 'X-Client-Platform';
  static const appVersionHeader = 'X-App-Version';

  /// Secure-storage key of the install's instance value.
  static const instanceStorageKey = 'client_instance';

  /// Length of the instance value (the contract allows 16–64).
  static const instanceLength = 32;

  static const _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  final SecureStorage _secureStorage;
  final DeviceInfoService _deviceInfoService;
  final Talker _talker;

  Future<Map<String, String>>? _headers;

  /// The instance value of this session; also used when secure storage
  /// fails, so requests never wait on it.
  String? _sessionInstance;

  /// Never throws: a storage or app-info failure is logged and the session
  /// falls back to an in-memory instance value.
  @override
  Future<Map<String, dynamic>> headers() => _headers ??= _load();

  Future<Map<String, String>> _load() async {
    final instance = await _instance();
    final version = await _appVersion();
    final platform = clientPlatform;
    return {
      instanceHeader: instance,
      platformHeader: ?platform,
      appVersionHeader: ?version,
    };
  }

  Future<String> _instance() async {
    try {
      final stored = await _secureStorage.read(key: instanceStorageKey);
      if (stored != null && stored.length == instanceLength) {
        return _sessionInstance = stored;
      }
      final created = _sessionInstance ??= _generate();
      await _secureStorage.write(key: instanceStorageKey, value: created);
      return created;
    } on Object catch (error, stackTrace) {
      _talker.handle(
        error,
        stackTrace,
        'Client instance storage failed; using an in-memory value',
      );
      return _sessionInstance ??= _generate();
    }
  }

  Future<String?> _appVersion() async {
    try {
      return contractAppVersion(
        (await _deviceInfoService.getAppInfo()).version,
      );
    } on Object catch (error, stackTrace) {
      _talker.handle(error, stackTrace, 'App version is unavailable');
      return null;
    }
  }

  static String _generate() {
    final random = Random.secure();
    return String.fromCharCodes(
      List.generate(
        instanceLength,
        (_) => _alphabet.codeUnitAt(random.nextInt(_alphabet.length)),
      ),
    );
  }

  static final _semver = RegExp(r'^\d+\.\d+\.\d+');

  /// The `X-App-Version` value for an installed version name: its leading
  /// `major.minor.patch`. The contract accepts only that form, while a
  /// flavor may add a suffix (Android `0.1.1-development`). Null when the
  /// name does not start with one, so the header is omitted.
  static String? contractAppVersion(String version) =>
      _semver.stringMatch(version);

  /// The contract `ClientPlatform` of this build: `ios`, `android` or
  /// `web`; null on other platforms (desktop development builds).
  static String? get clientPlatform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      _ => null,
    };
  }
}
