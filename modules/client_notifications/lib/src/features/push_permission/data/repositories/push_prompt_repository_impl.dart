import 'package:client_notifications/src/features/push_permission/data/datasources/push_prompt_local_data_source.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PushPromptRepository)
class PushPromptRepositoryImpl implements PushPromptRepository {
  const PushPromptRepositoryImpl(this._local);

  final PushPromptLocalDataSource _local;

  @override
  FutureEither<bool> explanationShown() =>
      _guard('explanationShown', _local.explanationShown);

  @override
  FutureEither<Unit> markExplanationShown() =>
      _guard('markExplanationShown', () async {
        await _local.markExplanationShown();
        return unit;
      });

  @override
  FutureEither<bool> deniedBannerDismissed() =>
      _guard('deniedBannerDismissed', _local.deniedBannerDismissed);

  @override
  FutureEither<Unit> markDeniedBannerDismissed() =>
      _guard('markDeniedBannerDismissed', () async {
        await _local.markDeniedBannerDismissed();
        return unit;
      });

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
