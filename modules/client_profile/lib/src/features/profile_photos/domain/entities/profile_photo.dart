import 'package:equatable/equatable.dart';

/// A photo on the own profile, as the photo actions need it (BRQ-02 S9).
class ProfilePhoto extends Equatable {
  const ProfilePhoto({required this.url, this.mediaId, this.altText});

  final String url;

  /// Null when the server gave none: the photo can be changed, not
  /// described, removed with "Undo" or restored.
  final String? mediaId;
  final String? altText;

  @override
  List<Object?> get props => [url, mediaId, altText];
}
