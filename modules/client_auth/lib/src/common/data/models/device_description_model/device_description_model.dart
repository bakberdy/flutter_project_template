import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_description_model.g.dart';

/// The platform a request comes from.
enum DevicePlatform { ios, android, other }

/// What a request tells the server about the device: enough to label the
/// session in a session list, never an identifier.
@JsonSerializable()
class DeviceDescriptionModel extends Equatable {
  const DeviceDescriptionModel({required this.platform, this.label});

  factory DeviceDescriptionModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceDescriptionModelFromJson(json);

  final DevicePlatform platform;

  /// The device model, at most [maxLabelLength] characters; null when
  /// unknown.
  final String? label;

  static const maxLabelLength = 128;

  Map<String, dynamic> toJson() => _$DeviceDescriptionModelToJson(this);

  @override
  List<Object?> get props => [platform, label];
}
