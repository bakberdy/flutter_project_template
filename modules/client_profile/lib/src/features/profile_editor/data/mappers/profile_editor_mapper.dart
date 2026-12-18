import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';

extension EditableProfileRecordMapper on ProfileRecord {
  EditableProfile toEditable() => EditableProfile(displayName: displayName);
}
