import 'package:core/core.dart';

final class GetAppLocaleUseCaseEvent extends AnalyticsEvent {
  const GetAppLocaleUseCaseEvent({required super.name, super.properties});

  factory GetAppLocaleUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => GetAppLocaleUseCaseEvent(
    name: 'get_app_locale_usecase_success',
    properties: properties,
  );

  factory GetAppLocaleUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => GetAppLocaleUseCaseEvent(
    name: 'get_app_locale_usecase_failure',
    properties: properties,
  );
}

final class SetAppLocaleUseCaseEvent extends AnalyticsEvent {
  const SetAppLocaleUseCaseEvent({required super.name, super.properties});

  factory SetAppLocaleUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => SetAppLocaleUseCaseEvent(
    name: 'set_app_locale_usecase_success',
    properties: properties,
  );

  factory SetAppLocaleUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => SetAppLocaleUseCaseEvent(
    name: 'set_app_locale_usecase_failure',
    properties: properties,
  );
}
