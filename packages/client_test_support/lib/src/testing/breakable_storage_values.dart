import 'dart:collection';

import 'package:flutter/services.dart';

/// What the secure storage of the device holds, as its in-memory plugin reads
/// and writes it. While [broken] is true every call fails, as on a device
/// whose keystore stopped working; what was saved is still there.
class BreakableStorageValues extends MapBase<String, String> {
  final Map<String, String> _values = {};

  bool broken = false;

  Map<String, String> get _open =>
      broken ? throw PlatformException(code: 'Exception encountered') : _values;

  @override
  Iterable<String> get keys => _open.keys;

  @override
  String? operator [](Object? key) => _open[key];

  @override
  void operator []=(String key, String value) => _open[key] = value;

  @override
  String? remove(Object? key) => _open.remove(key);

  @override
  void clear() => _open.clear();
}
