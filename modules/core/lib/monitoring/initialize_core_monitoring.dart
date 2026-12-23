import 'package:bloc/bloc.dart';
import 'package:core/monitoring/analytics/analytics.dart';
import 'package:core/monitoring/analytics/providers/talker_analytics_provider.dart';
import 'package:core/monitoring/crashlytics/crashlytics.dart';
import 'package:core/monitoring/crashlytics/providers/talker_crash_provider.dart';
import 'package:talker/talker.dart';
import 'package:talker_bloc_logger/talker_bloc_logger_observer.dart';
import 'package:talker_bloc_logger/talker_bloc_logger_settings.dart';

void initializeCoreMonitoring(
  Talker talker, {
  bool enableAnalytics = true,
  bool enableCrashlytics = true,
  List<AnalyticsProvider> analyticsProviders = const [],
}) {
  Analytics.initialize([
    TalkerAnalyticsProvider(talker),
    ...analyticsProviders,
  ], enableAnalytics: enableAnalytics);
  Crashlytics.initialize([
    TalkerCrashProvider(talker),
  ], enableCrashlytics: enableCrashlytics);
  Bloc.observer = MultiBlocObserver(
    observers: [
      TalkerBlocObserver(
        talker: talker,
        settings: const TalkerBlocLoggerSettings(
          printEventFullData: false,
          printStateFullData: false,
        ),
      ),
    ],
  );
}
