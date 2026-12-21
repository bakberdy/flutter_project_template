import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The answers on the device's [LocalStorage]; they outlive a sign-out, as
/// the OS permission does.
@Singleton(as: PushPromptRepository)
class LocalPushPromptRepository implements PushPromptRepository {
  LocalPushPromptRepository(this._storage);

  static const explanationKey = 'push_explanation_shown';
  static const deniedBannerKey = 'push_denied_banner_dismissed';

  final LocalStorage _storage;

  @override
  FutureEither<bool> explanationShown() => _guard(
    'explanationShown',
    () => _storage.containsKey(key: explanationKey),
  );

  @override
  FutureEither<Unit> markExplanationShown() =>
      _guard('markExplanationShown', () async {
        await _storage.write(key: explanationKey, value: 'true');
        return unit;
      });

  @override
  FutureEither<bool> deniedBannerDismissed() => _guard(
    'deniedBannerDismissed',
    () => _storage.containsKey(key: deniedBannerKey),
  );

  @override
  FutureEither<Unit> markDeniedBannerDismissed() =>
      _guard('markDeniedBannerDismissed', () async {
        await _storage.write(key: deniedBannerKey, value: 'true');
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
