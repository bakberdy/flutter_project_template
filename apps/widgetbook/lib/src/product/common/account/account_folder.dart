import 'package:core/core.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Common / Account`: the account and notification components of
/// `shared` that feature modules use: the welcome art, the sign-out choices,
/// the code-limit sheet and a notification row. Each use case sits in a stage
/// with a container-width knob. Sample texts are catalogue content, not app
/// text.
abstract final class AccountFolder {
  static const String name = 'Account';

  /// Families in catalogue order.
  static const List<String> families = [
    'AuthHero',
    'LogoutOptions',
    'NotificationItem',
    'OtpLimitDialog',
  ];

  static const String thisDeviceLabel = 'This device only';
  static const String thisDeviceDescription =
      'You stay signed in on your other devices';
  static const String allDevicesLabel = 'All devices';
  static const String allDevicesDescription =
      'You will need to sign in again everywhere';
  static const String cancelLabel = 'Cancel';

  /// The `thisDeviceButton`, `allDevicesButton` and `cancelButton` of the
  /// logout use cases, by use case name.
  static const Map<String, (ButtonStatus, ButtonStatus, ButtonStatus)>
  logoutVariants = {
    'Default': (
      ButtonStatus.enabled,
      ButtonStatus.enabled,
      ButtonStatus.enabled,
    ),
    'Signing Out This Device': (
      ButtonStatus.loading,
      ButtonStatus.disabled,
      ButtonStatus.disabled,
    ),
    'Signing Out All Devices': (
      ButtonStatus.disabled,
      ButtonStatus.loading,
      ButtonStatus.disabled,
    ),
  };

  static const String notificationTitle = 'Order shipped';
  static const String notificationMessage =
      'Your order is on its way and arrives tomorrow.';
  static const String notificationTime = '5 minutes ago';

  /// Whether the notification starts read, by use case name.
  static const Map<String, bool> notificationVariants = {
    'Unread': false,
    'Read': true,
  };

  static const String otpTitle = 'Too many attempts';
  static const String otpMessage =
      'You entered the wrong code too many times. Try again later.';
  static const String otpWaitingTimer = 'Try again in 59:12';
  static const String otpReadyTimer = 'You can try again now';
  static const String otpRetryLabel = 'Try again';
  static const String otpBackLabel = 'Back to the phone number';

  /// Whether the wait is over, by use case name.
  static const Map<String, bool> otpVariants = {
    'Waiting': false,
    'Ready': true,
  };

  static List<WidgetbookComponent> components() => [
    _authHero(),
    _logoutOptions(),
    _notificationItem(),
    _otpLimitDialog(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _authHero() => WidgetbookComponent(
    name: 'AuthHero',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: const AuthHero(),
        ),
      ),
    ],
  );

  static WidgetbookComponent _logoutOptions() => WidgetbookComponent(
    name: 'LogoutOptions',
    useCases: [
      for (final MapEntry(key: variant, value: (here, everywhere, cancel))
          in logoutVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: LogoutOptions(
              thisDeviceLabel: thisDeviceLabel,
              thisDeviceDescription: thisDeviceDescription,
              onThisDevice: () {},
              allDevicesLabel: allDevicesLabel,
              allDevicesDescription: allDevicesDescription,
              onAllDevices: () {},
              cancelLabel: cancelLabel,
              onCancel: () {},
              thisDeviceButton: here,
              allDevicesButton: everywhere,
              cancelButton: cancel,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _notificationItem() => WidgetbookComponent(
    name: 'NotificationItem',
    useCases: [
      for (final MapEntry(key: variant, value: read)
          in notificationVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final type = context.knobs.object.dropdown(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Type',
              options: NotificationType.values,
              labelBuilder: (value) => value.name,
            );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: read,
                builder: (context, value, onChanged) => NotificationItem(
                  type: type,
                  typeLabel: type.name,
                  title: notificationTitle,
                  message: notificationMessage,
                  time: notificationTime,
                  read: value,
                  onTap: () => onChanged(true),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _otpLimitDialog() => WidgetbookComponent(
    name: 'OtpLimitDialog',
    useCases: [
      for (final MapEntry(key: variant, value: ready) in otpVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: OtpLimitDialog(
              title: otpTitle,
              message: otpMessage,
              timer: ready ? otpReadyTimer : otpWaitingTimer,
              retryButton: ButtonStatus.fromEnabled(enabled: ready),
              retryLabel: otpRetryLabel,
              onRetry: () {},
              backLabel: otpBackLabel,
              onBack: () {},
            ),
          ),
        ),
    ],
  );
}
