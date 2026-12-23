import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  const event = AnalyticsEvent(name: AnalyticsEventNames.appOpened);

  setUpAll(() => registerFallbackValue(event));

  tearDown(sl.reset);

  test(
    'passes everything to every provider of the registered object',
    () async {
      final providers = [_MockProvider(), _MockProvider()];
      for (final provider in providers) {
        when(() => provider.track(any())).thenAnswer((_) async {});
        when(() => provider.setUserId(any())).thenAnswer((_) async {});
        when(() => provider.setUserProperty(any())).thenAnswer((_) async {});
      }
      sl.registerSingleton(Analytics(providers));

      await Analytics.track(event);
      await Analytics.setUserId('id');
      await Analytics.setUserProperty({'plan': 'free'});

      for (final provider in providers) {
        verifyInOrder([
          () => provider.track(event),
          () => provider.setUserId('id'),
          () => provider.setUserProperty({'plan': 'free'}),
        ]);
      }
    },
  );

  test('does nothing while no object is registered', () async {
    await expectLater(Analytics.track(event), completes);
  });
}

class _MockProvider extends Mock implements AnalyticsProvider {}
