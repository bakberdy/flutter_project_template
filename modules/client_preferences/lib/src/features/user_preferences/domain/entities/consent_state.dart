import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_document.dart';
import 'package:equatable/equatable.dart';

/// The current state of one consent.
class ConsentState extends Equatable {
  const ConsentState({
    required this.granted,
    required this.documents,
    this.changedAt,
    this.resetForNewText = false,
  });

  final bool granted;

  /// The document versions in force; sent with a grant (R6).
  final List<ConsentDocument> documents;
  final DateTime? changedAt;

  /// Withdrawn because its text changed materially (BRQ-10 A8).
  final bool resetForNewText;

  ConsentState copyWith({bool? granted}) => ConsentState(
    granted: granted ?? this.granted,
    documents: documents,
    changedAt: changedAt,
    resetForNewText: resetForNewText && granted != true,
  );

  @override
  List<Object?> get props => [granted, documents, changedAt, resetForNewText];
}
