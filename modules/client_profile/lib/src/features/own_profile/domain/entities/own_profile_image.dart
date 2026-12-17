import 'package:equatable/equatable.dart';

/// An uploaded avatar or cover ready to display (`MediaImage`).
class OwnProfileImage extends Equatable {
  const OwnProfileImage({required this.url, this.altText, this.mediaId});

  /// Absolute, or relative to the API host.
  final String url;

  /// Description for screen readers; null when the owner gave none.
  final String? altText;

  /// The media object, to describe, remove or restore it (BRQ-02 S9).
  final String? mediaId;

  @override
  List<Object?> get props => [url, altText, mediaId];
}
