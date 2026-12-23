/// Test-only fakes and helpers of the mobile app. See the README.
///
/// A dev dependency of `apps/client_app` and the `client_*` modules; never
/// imported from shipped code.
library;

export 'src/client_auth/client_auth_fakes.dart';
export 'src/client_notifications/client_notifications_fakes.dart';
export 'src/client_preferences/client_preferences_fakes.dart';
export 'src/client_profile/account_fakes.dart';
export 'src/client_profile/profile_fakes.dart';
export 'src/testing/breakable_storage_values.dart';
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
export 'src/testing/recording_navigation_bloc.dart';
export 'src/testing/sample_api_errors.dart';
export 'src/testing/sample_backend.dart';
export 'src/testing/selective_get_it_helper.dart';
export 'src/testing/shown_when.dart';
