import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';

/// The profile of a new account: a name and a phone number, no picture.
OwnProfile profile({String? avatarUrl}) => OwnProfile(
  displayName: 'Aida Nur',
  avatarUrl: avatarUrl,
  phoneNumber: '+1 202 555 0143',
);
