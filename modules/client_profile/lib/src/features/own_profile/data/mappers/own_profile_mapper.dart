import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';

extension ProfileRecordMapper on ProfileRecord {
  OwnProfile toEntity() => OwnProfile(
    displayName: displayName,
    avatarUrl: avatarUrl,
    phoneNumber: phoneNumber,
    linkedProvider: linkedProvider,
  );
}
