import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The answers of the user about push, in the device's [LocalStorage]; they
/// outlive a sign-out, as the OS permission does. A storage error is thrown,
/// and the repository maps it.
abstract interface class PushPromptLocalDataSource {
  Future<bool> explanationShown();

  Future<void> markExplanationShown();

  Future<bool> deniedBannerDismissed();

  Future<void> markDeniedBannerDismissed();
}

@LazySingleton(as: PushPromptLocalDataSource)
class PushPromptLocalDataSourceImpl implements PushPromptLocalDataSource {
  const PushPromptLocalDataSourceImpl(this._storage);

  static const explanationKey = 'push_explanation_shown';
  static const deniedBannerKey = 'push_denied_banner_dismissed';

  final LocalStorage _storage;

  @override
  Future<bool> explanationShown() => _storage.containsKey(key: explanationKey);

  @override
  Future<void> markExplanationShown() =>
      _storage.write(key: explanationKey, value: 'true');

  @override
  Future<bool> deniedBannerDismissed() =>
      _storage.containsKey(key: deniedBannerKey);

  @override
  Future<void> markDeniedBannerDismissed() =>
      _storage.write(key: deniedBannerKey, value: 'true');
}
