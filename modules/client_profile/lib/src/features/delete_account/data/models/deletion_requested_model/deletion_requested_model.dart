import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deletion_requested_model.g.dart';

/// The answer to a deletion request.
@JsonSerializable()
class DeletionRequestedModel extends DeletionRequested {
  const DeletionRequestedModel({required super.dueOn});

  factory DeletionRequestedModel.fromJson(Map<String, dynamic> json) =>
      _$DeletionRequestedModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeletionRequestedModelToJson(this);
}
