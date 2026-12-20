import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_version_gate_model.g.dart';

/// How strongly the server asks for a newer version of the app. The kind
/// travels as `none`, `optional` or `required`; another value cannot be read.
@JsonSerializable(converters: [_KindConverter()])
class AppVersionGateModel extends AppVersionGate {
  const AppVersionGateModel({
    required super.kind,
    required super.latestVersion,
    super.storeUrl,
  });

  factory AppVersionGateModel.fromJson(Map<String, dynamic> json) =>
      _$AppVersionGateModelFromJson(json);

  Map<String, dynamic> toJson() => _$AppVersionGateModelToJson(this);
}

class _KindConverter implements JsonConverter<AppUpdateKind, String> {
  const _KindConverter();

  @override
  AppUpdateKind fromJson(String json) => switch (json) {
    'none' => AppUpdateKind.none,
    'optional' => AppUpdateKind.optional,
    'required' => AppUpdateKind.mandatory,
    _ => throw FormatException('Unknown update kind: $json.'),
  };

  @override
  String toJson(AppUpdateKind object) => switch (object) {
    AppUpdateKind.none => 'none',
    AppUpdateKind.optional => 'optional',
    AppUpdateKind.mandatory => 'required',
  };
}
