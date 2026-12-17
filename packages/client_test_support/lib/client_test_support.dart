/// Test-only fakes and helpers of the mobile app. See the README.
///
/// A dev dependency of `apps/client_app` and the `client_*` modules; never
/// imported from shipped code.
library;

export 'src/client_attendance/client_attendance_fakes.dart';
export 'src/client_auth/client_auth_fakes.dart';
export 'src/client_chats/client_chats_fakes.dart';
export 'src/client_events/event_organizer_fakes.dart';
export 'src/client_events/event_page_fakes.dart';
export 'src/client_feed/client_feed_fakes.dart';
export 'src/client_notifications/client_notifications_fakes.dart';
export 'src/client_plans/client_plans_fakes.dart';
export 'src/client_preferences/client_preferences_fakes.dart';
export 'src/client_profile/account_fakes.dart';
export 'src/client_profile/profile_fakes.dart';
export 'src/client_safety/client_safety_fakes.dart';
export 'src/shared/shared_fakes.dart';
export 'src/testing/client_api_error.dart';
export 'src/testing/client_fake_environment.dart';
export 'src/testing/client_layout.dart';
export 'src/testing/client_screen_pump.dart';
export 'src/testing/client_test_router.dart';
export 'src/testing/client_viewer.dart';
export 'src/testing/double_tap.dart';
export 'src/testing/fake_aware_get_it_helper.dart';
export 'src/testing/fake_call_control.dart';
export 'src/testing/layout_expectations.dart';
export 'src/testing/loading_button_expectations.dart';
export 'src/testing/shown_when.dart';
