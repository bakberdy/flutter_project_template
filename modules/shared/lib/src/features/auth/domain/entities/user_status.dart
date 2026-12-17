import 'package:json_annotation/json_annotation.dart';

/// Contract `AccountStatus`, as far as the clients act on it.
///
/// [suspended] and [banned] accounts keep a restricted session (BRQ-01
/// A19, Story 101.6); the user sees a full-screen state instead of the
/// app. [deletionRequested] and [deleted] accounts see the deletion state.
@JsonEnum(fieldRename: FieldRename.snake)
enum UserStatus { active, suspended, banned, deletionRequested, deleted }
