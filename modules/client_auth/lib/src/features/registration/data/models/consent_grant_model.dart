import 'package:equatable/equatable.dart';

/// A consent the person gave, with the exact version they saw.
class ConsentGrantModel extends Equatable {
  const ConsentGrantModel({required this.id, required this.version});

  final String id;
  final String version;

  @override
  List<Object?> get props => [id, version];
}
