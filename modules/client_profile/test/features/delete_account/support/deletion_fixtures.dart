import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';

const preview = DeletionPreview(erasureWorkingDays: 15);

final requested = DeletionRequested(dueOn: DateTime(2026, 12, 21));
