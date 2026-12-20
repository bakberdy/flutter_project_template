import 'package:core/core.dart';

final class GetUserThemeUseCaseEvent extends AnalyticsEvent {
  const GetUserThemeUseCaseEvent({required super.name, super.properties});

  factory GetUserThemeUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => GetUserThemeUseCaseEvent(
    name: 'get_user_theme_usecase_success',
    properties: properties,
  );

  factory GetUserThemeUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => GetUserThemeUseCaseEvent(
    name: 'get_user_theme_usecase_failure',
    properties: properties,
  );
}

final class SetUserThemeUseCaseEvent extends AnalyticsEvent {
  const SetUserThemeUseCaseEvent({required super.name, super.properties});

  factory SetUserThemeUseCaseEvent.success({
    Map<String, dynamic>? properties,
  }) => SetUserThemeUseCaseEvent(
    name: 'set_user_theme_usecase_success',
    properties: properties,
  );

  factory SetUserThemeUseCaseEvent.failure({
    required Map<String, dynamic> properties,
  }) => SetUserThemeUseCaseEvent(
    name: 'set_user_theme_usecase_failure',
    properties: properties,
  );
}
