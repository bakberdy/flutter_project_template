import 'package:equatable/equatable.dart';

/// An uploaded avatar or cover ready to display (`MediaImage`).
class PublicProfileImage extends Equatable {
  const PublicProfileImage({required this.url, this.altText});

  /// Absolute, or relative to the API host.
  final String url;

  /// Description for screen readers; null when the owner gave none.
  final String? altText;

  @override
  List<Object?> get props => [url, altText];
}
