/// Reads the language of the device interface (push texts are written in it).
/// It reads in-memory platform state and cannot fail.
abstract interface class DeviceLocaleDataSource {
  /// The language code of the device locale, for example `ru`.
  String get languageCode;
}
