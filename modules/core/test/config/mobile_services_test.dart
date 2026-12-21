import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MobileServices', () {
    test('reads gms and no-gms', () {
      expect(MobileServices.parse('gms'), MobileServices.gms);
      expect(MobileServices.parse('no-gms'), MobileServices.noGms);
    });

    test('tryParse answers null for an unknown value', () {
      expect(MobileServices.tryParse('nogms'), isNull);
      expect(MobileServices.tryParse(''), isNull);
    });

    test('parse says what to pass when the value is missing or unknown', () {
      expect(
        () => MobileServices.parse(''),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('not set'), contains('SERVICES=gms')),
          ),
        ),
      );
      expect(
        () => MobileServices.parse('huawei'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('"huawei"'),
          ),
        ),
      );
    });

    test('the injectable environments are the value names', () {
      expect(gmsServices.name, MobileServices.gms.name);
      expect(noGmsServices.name, MobileServices.noGms.name);
    });

    test(
      'Env.services stops a build without the define',
      () => expect(() => Env.services, throwsStateError),
      // Tests normally run without SERVICES, as an app started without it.
      skip: const bool.hasEnvironment('SERVICES') ? 'SERVICES is set' : false,
    );
  });
}
