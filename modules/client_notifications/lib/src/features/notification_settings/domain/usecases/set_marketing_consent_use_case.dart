import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Ticks or unticks "Recommendations and news" (consent C5, BRQ-10 S2 steps
/// 2 and 4, AC7): recorded with the time, the text version and the method,
/// the same consent as in Settings.
@lazySingleton
class SetMarketingConsentUseCase extends UseCase<MarketingConsent, bool> {
  SetMarketingConsentUseCase(this._marketing);

  final MarketingConsentStore _marketing;

  @override
  FutureEither<MarketingConsent> call(bool params) =>
      _marketing.record(granted: params);
}
