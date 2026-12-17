/// Reads the language of the device interface (push texts are written in it,
/// BRQ-10 R5). It reads in-memory platform state and cannot fail.
abstract interface class DeviceLocaleReader {
  /// The language code of the device locale, for example `ru`.
  String get languageCode;
}
