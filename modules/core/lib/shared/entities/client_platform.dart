import 'package:flutter/foundation.dart';

/// The platform of this build, as the label a backend call can send.
abstract final class ClientPlatform {
  /// `ios` or `android`; null on any other platform (a desktop development
  /// run).
  static String? get name => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => null,
  };
}
