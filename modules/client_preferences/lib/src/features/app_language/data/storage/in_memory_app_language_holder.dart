import 'dart:async';

import 'package:client_preferences/src/features/app_language/domain/contracts/app_language_holder.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Holds the interface language in memory only: it is read again at start.
@Singleton(as: AppLanguageHolder)
class InMemoryAppLanguageHolder implements AppLanguageHolder {
  final _changes = StreamController<UserLanguage?>.broadcast();
  var _known = false;
  UserLanguage? _language;

  @override
  Stream<UserLanguage?> watch() async* {
    if (_known) yield _language;
    yield* _changes.stream;
  }

  @override
  void hold(UserLanguage? language) {
    if (_known && _language == language) return;
    _known = true;
    _language = language;
    _changes.add(language);
  }
}
