import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';

extension UserOwnProfileResponseMapper on UserOwnProfileResponse {
  OwnProfile toEntity() =>
      OwnProfile(displayName: displayName, avatar: avatar?.toEntity());
}

extension on MediaImage {
  OwnProfileImage toEntity() => OwnProfileImage(
    url: url,
    altText: altText,
    mediaId: mediaId,
  );
}
