import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' hide test;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/posting_session_refresher.dart';
import '../support/sample_api_error_interpreter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CorePackageModule().init(GetItHelper(sl));
    sl
      ..registerSingleton<SessionRefresher>(const PostingSessionRefresher())
      ..registerSingleton<ApiErrorInterpreter>(
        const SampleApiErrorInterpreter(),
      );
  });

  tearDown(sl.reset);

  test('one lock guards the tokens for everyone who asks for it', () {
    expect(sl<Lock>(), same(sl<Lock>()));
    expect(sl<ApiClientFactory>().sessionLock, same(sl<Lock>()));
  });

  test('a request takes its headers from the list the app registers', () {
    final providers = sl<ApiClientFactory>().headersProviders;
    expect(providers(), isEmpty);

    final language = _MockHeadersProvider();
    sl.registerSingleton<List<ApiRequestHeadersProvider>>([language]);

    expect(providers(), [language]);
  });

  test('nothing is tracked in a build without analytics', () async {
    final provider = _MockAnalyticsProvider();
    sl.registerSingleton<List<AnalyticsProvider>>([provider]);

    await Analytics.track(
      const AnalyticsEvent(name: AnalyticsEventNames.appOpened),
    );

    expect(Env.analytics.enabled, isFalse);
    verifyZeroInteractions(provider);
  });

  group('the log', () {
    late List<String?> console;

    setUp(() {
      console = [];
      final previous = debugPrint;
      debugPrint = (message, {wrapWidth}) => console.add(message);
      addTearDown(() => debugPrint = previous);
    });

    /// One entry for each way the app writes to its log.
    void writeEntries() {
      sl<Talker>()
        ..info('a message')
        ..error('an error', StateError('error'), StackTrace.current)
        ..handle(StateError('handled'), StackTrace.current, 'a handled error')
        ..logCustom(TalkerLog('a page', key: TalkerKey.route));
    }

    test('keeps and prints nothing in a build without ENABLE_LOGGING', () {
      writeEntries();

      expect(Env.logging.enabled, isFalse);
      expect(sl<Talker>().history, isEmpty);
      expect(console, isEmpty);
    });

    test('keeps and prints every entry while it is on', () {
      sl<Talker>().enable();

      writeEntries();

      expect(sl<Talker>().history, hasLength(4));
      expect(console, hasLength(4));
    });
  });
}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}
