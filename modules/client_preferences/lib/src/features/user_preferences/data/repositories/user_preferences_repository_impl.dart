import 'dart:async';

import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/system_app_language_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/user_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: UserPreferencesRepository)
class UserPreferencesRepositoryImpl implements UserPreferencesRepository {
  UserPreferencesRepositoryImpl(
    this._localDataSource,
    this._languageSync,
    this._systemAppLanguage,
  );
  final UserPreferencesLocalDataSource _localDataSource;
  final InterfaceLanguageSync _languageSync;
  final SystemAppLanguageDataSource _systemAppLanguage;

  @override
  FutureEither<UserTheme?> getTheme() async {
    try {
      return Right(await _readLocalTheme());
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.getTheme'));
    }
  }

  @override
  FutureEither<UserLanguage?> getLanguage() async {
    try {
      final stored = await _readLocalLanguage();
      if (!await _systemAppLanguage.isSupported()) {
        return Right(stored);
      }
      return Right(await _syncWithSystemAppLanguage(stored));
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.getLanguage'));
    }
  }

  @override
  FutureEither<void> setTheme(UserTheme theme) async {
    try {
      // The contract has no theme setting: it stays on the device
      // (Story 102.5, D3).
      await _writeLocalTheme(theme);
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.setTheme'));
    }
  }

  @override
  FutureEither<void> setLanguage(UserLanguage? language) async {
    try {
      // The system settings first: when they refuse, nothing is stored and
      // the requests keep asking for the language still on screen.
      if (await _systemAppLanguage.isSupported()) {
        await _systemAppLanguage.write(language?.languageCode);
        await _markSystemAppLanguageLinked();
      }
      // Null is "system default": nothing is stored (BRQ-02 R11).
      await _storeLocalLanguage(language);
      unawaited(_pushLanguage(language));
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.setLanguage'));
    }
  }

  /// The choice goes to `users_update_settings`; a guest, or no connection,
  /// keeps the choice on the device only.
  Future<void> _pushLanguage(UserLanguage? language) async {
    // A failure is ignored: the choice stays on the device.
    await _languageSync.push(language?.languageCode);
  }

  /// Keeps the choice made in the app and the app's language in the system
  /// settings the same, and returns the language to use.
  Future<UserLanguage?> _syncWithSystemAppLanguage(
    UserLanguage? stored,
  ) async {
    final linked =
        await _localDataSource.getUserPreference(
          key: ClientPreferencesConstants.systemAppLanguageLinkedStorageKey,
        ) !=
        null;
    if (!linked) {
      await _markSystemAppLanguageLinked();
      // A choice made in the app before the two were linked is kept: it goes
      // to the system settings once.
      if (stored != null) {
        await _systemAppLanguage.write(stored.languageCode);
        return stored;
      }
    }
    // The system settings changed the language: that choice wins and is
    // saved like one made in the app.
    final system = UserLanguage.fromLanguageCode(
      await _systemAppLanguage.read(),
    );
    if (system != stored) {
      await _storeLocalLanguage(system);
      unawaited(_pushLanguage(system));
    }
    return system;
  }

  Future<void> _markSystemAppLanguageLinked() =>
      _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.systemAppLanguageLinkedStorageKey,
        value: 'true',
      );

  Future<void> _storeLocalLanguage(UserLanguage? language) => language == null
      ? _localDataSource.removeUserPreference(
          key: ClientPreferencesConstants.localeStorageKey,
        )
      : _writeLocalLanguage(language);

  Future<UserLanguage?> _readLocalLanguage() async {
    final value = await _localDataSource.getUserPreference(
      key: ClientPreferencesConstants.localeStorageKey,
    );
    if (value == null) {
      return null;
    }
    return UserLanguage.fromLanguageCode(value);
  }

  Future<void> _writeLocalLanguage(UserLanguage language) =>
      _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.localeStorageKey,
        value: language.name,
      );

  Future<UserTheme?> _readLocalTheme() async {
    final value = await _localDataSource.getUserPreference(
      key: ClientPreferencesConstants.themeModeStorageKey,
    );
    if (value == null) {
      return null;
    }
    return UserTheme.values.byName(value);
  }

  Future<void> _writeLocalTheme(UserTheme theme) =>
      _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.themeModeStorageKey,
        value: theme.name,
      );
}
