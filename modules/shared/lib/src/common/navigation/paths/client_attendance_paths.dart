import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the attendance module that other modules open (BRQ-08).
abstract final class ClientAttendancePaths {
  /// A root path: the Organizer's QR code over the whole app (Story 108.1).
  static const String eventQr = '/event-qr/:eventId';

  /// A root path: the in-app scanner over the whole app (Story 108.2).
  static const String scanner = '/event-scanner/:eventId';

  /// A root path: «Кто был» over the whole app (Story 108.4).
  static const String checkOff = '/event-check-off/:eventId';

  static String eventQrOf(String eventId) =>
      buildClientPath(eventQr, params: {'eventId': eventId});

  static String scannerOf(String eventId) =>
      buildClientPath(scanner, params: {'eventId': eventId});

  static String checkOffOf(String eventId) =>
      buildClientPath(checkOff, params: {'eventId': eventId});
}
