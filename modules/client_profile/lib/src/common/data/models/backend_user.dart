import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:equatable/equatable.dart';

/// The signed-in person as the server's current-user answer carries it
/// (`GET /auth/me`): the fields the profile screens use, nothing else.
class BackendUser extends Equatable {
  const BackendUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.image,
    this.phone,
  });

  /// Reads the answer. Throws a [FormatException] when the id or a name is
  /// missing, so the repository reports an invalid response.
  factory BackendUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final firstName = json['firstName'];
    final lastName = json['lastName'];
    if (id is! num || firstName is! String || lastName is! String) {
      throw const FormatException('The current user answer is unreadable.');
    }
    final image = json['image'];
    final phone = json['phone'];
    return BackendUser(
      id: id.toInt(),
      firstName: firstName,
      lastName: lastName,
      image: image is String && image.isNotEmpty ? image : null,
      phone: phone is String && phone.isNotEmpty ? phone : null,
    );
  }

  final int id;
  final String firstName;
  final String lastName;
  final String? image;
  final String? phone;

  /// The one name the app shows: the first and the last name together.
  String get displayName => '$firstName $lastName'.trim();

  ProfileRecord toProfileRecord({String? displayNameOverride}) => ProfileRecord(
    displayName: displayNameOverride ?? displayName,
    avatarUrl: image,
    phoneNumber: phone,
  );

  @override
  List<Object?> get props => [id, firstName, lastName, image, phone];
}
