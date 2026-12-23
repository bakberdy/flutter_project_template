import 'package:core/core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The [LocalStorage] as an app that just started reads it from the device.
Future<LocalStorage> localStorageOfDevice() async {
  // The next instance reads what was saved, not what this one remembers.
  SharedPreferences.resetStatic();
  return SharedPreferencesStorage(await SharedPreferences.getInstance());
}
