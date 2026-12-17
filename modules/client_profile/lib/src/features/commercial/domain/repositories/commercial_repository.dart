import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Sets the Commercial label (`users_set_commercial_status`).
abstract interface class CommercialRepository {
  FutureEither<Unit> set({required bool isCommercial});
}
