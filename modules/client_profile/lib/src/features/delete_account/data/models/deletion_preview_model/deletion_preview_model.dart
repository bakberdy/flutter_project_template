import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deletion_preview_model.g.dart';

/// What deleting the account does, as the data source reports it.
@JsonSerializable()
class DeletionPreviewModel extends DeletionPreview {
  const DeletionPreviewModel({required super.erasureDays});

  factory DeletionPreviewModel.fromJson(Map<String, dynamic> json) =>
      _$DeletionPreviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeletionPreviewModelToJson(this);
}
