import 'package:equatable/equatable.dart';

/// The platform a request comes from.
enum DevicePlatform { ios, android, other }

/// What a request tells the server about the device: enough to label the
/// session in a session list, never an identifier.
class DeviceDescription extends Equatable {
  const DeviceDescription({required this.platform, this.label});

  final DevicePlatform platform;

  /// The device model, at most [maxLabelLength] characters; null when
  /// unknown.
  final String? label;

  static const maxLabelLength = 128;

  @override
  List<Object?> get props => [platform, label];
}
