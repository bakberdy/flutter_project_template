// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/user_preferences/data/datasources/system_app_language_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The per-app language the operating system keeps, in place of the
/// `app/app_language` platform channel (the real one throws
/// `MissingPluginException` in a widget test).
///
/// By default the platform keeps no per-app language ([supported] is false),
/// as on Android before 13 and on the web: the choice stays in the app.
/// A test turns [supported] on to play iOS and Android 13 and later, and
/// sets [systemLanguage] to play a change made in the system settings.
///
/// Reading and writing go through `FakeCallControl` like a remote call, so a
/// test can hold or fail them (a language row shows its loading state while
/// the write is held).
class FakeSystemAppLanguageDataSource implements SystemAppLanguageDataSource {
  /// Asks whether the platform keeps a per-app language.
  static const isSupportedOp = 'system_app_language.isSupported';

  /// Reads the language chosen in the system settings.
  static const readOp = 'system_app_language.read';

  /// Writes the app's language to the system settings.
  static const writeOp = 'system_app_language.write';

  /// Whether the platform keeps a per-app language.
  bool supported = false;

  /// The language code chosen for the app in the system settings; null when
  /// the app follows the device language.
  String? systemLanguage;

  /// Every value the app wrote to the system settings, oldest first
  /// (a null is "follow the device language").
  final List<String?> writes = [];

  @override
  Future<bool> isSupported() async {
    await FakeCallControl.instance.enter(isSupportedOp);
    return supported;
  }

  @override
  Future<String?> read() async {
    await FakeCallControl.instance.enter(readOp);
    return systemLanguage;
  }

  @override
  Future<void> write(String? languageCode) async {
    await FakeCallControl.instance.enter(writeOp);
    writes.add(languageCode);
    systemLanguage = languageCode;
  }
}
