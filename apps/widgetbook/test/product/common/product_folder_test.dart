import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:design_system_widgetbook/src/product/common/product_events_places.dart';
import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:design_system_widgetbook/src/product/common/product_folder.dart';
import 'package:design_system_widgetbook/src/product/common/product_messaging_account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  const families = {
    'ParticipantRow': ParticipantRow,
    'RequestRow': RequestRow,
    'ProfileHeader': ProfileHeader,
    'ProfileStats': ProfileStats,
    'ReliabilityCard': ReliabilityCard,
    'AttendanceSummary': AttendanceSummary,
    'EventCard': EventCard,
    'AttendanceConfirmation': AttendanceConfirmation,
    'QRCode': EventQrCode,
    'LocationCard': LocationCard,
    'PlaceRoute': PlaceRoute,
    'NotificationItem': NotificationItem,
    'MessageBubble': MessageBubble,
    'MessageComposer': MessageComposer,
    'AccountMenu': AccountMenu,
    'OTPLimitDialog': OtpLimitDialog,
    'AuthHero': AuthHero,
    'LogoutOptions': LogoutOptions,
    'RegistrationWall': RegistrationWall,
    'GuestWall': GuestWall,
    'ReportForm': ReportForm,
    'BlockConfirmation': BlockConfirmation,
    'EventFilterContent': EventFilterContent,
  };

  /// Use cases that show another public widget of the family.
  const useCaseTypes = {'ReportForm/Sent': ReportSent};

  List<WidgetbookComponent> components() => [
    ...ProductFolder.components(),
    ...ProductEventsPlaces.components(),
    ...ProductMessagingAccount.components(),
    ...ProductFiltersPickers.components(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  test('every product family has its Figma variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect([
      ...ProductFolder.families,
      ...ProductEventsPlaces.families,
      ...ProductMessagingAccount.families,
      ...ProductFiltersPickers.families,
    ], families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['ParticipantRow'], hasLength(7));
    expect(useCases['RequestRow'], hasLength(5));
    expect(useCases['ReliabilityCard'], ['Normal', 'Restricted']);
    expect(useCases['ProfileStats'], ['Shown', 'Pending']);
    expect(useCases['ProfileHeader'], ['Other', 'Own']);
    expect(useCases['AttendanceSummary'], ['Default']);
    expect(useCases['EventCard'], [
      'Available',
      'Joined',
      'Requested',
      'Waitlisted',
      'Full',
      'Cancelled',
    ]);
    expect(useCases['AttendanceConfirmation'], [
      'Pending',
      'Confirmed',
      'Expired',
    ]);
    expect(useCases['QRCode'], ['Active', 'Inactive', 'Loading']);
    expect(useCases['LocationCard'], ['None', 'Selected']);
    expect(useCases['PlaceRoute'], ['Visit', 'Meet', 'Both', 'RouteOnly']);
    expect(useCases['NotificationItem'], [
      'Reminder',
      'Update',
      'Invitation',
      'Request',
      'Chat',
      'Account',
    ]);
    expect(useCases['MessageBubble'], [
      'Incoming',
      'Outgoing Sending',
      'Outgoing Sent',
      'Outgoing Failed',
      'Outgoing Retry loading',
      'Removed',
    ]);
    expect(useCases['MessageComposer'], [
      'Empty',
      'Text',
      'Sending',
      'Disabled',
    ]);
    expect(useCases['AccountMenu'], ['Signed In', 'Signed Out']);
    expect(useCases['OTPLimitDialog'], ['Panel', 'Content']);
    expect(useCases['AuthHero'], ['Default']);
    expect(useCases['LogoutOptions'], ['Default']);
    expect(useCases['RegistrationWall'], [
      'Profile',
      'My profile',
      'MyEvents',
      'Notifications',
    ]);
    expect(useCases['GuestWall'], ['Tab', 'Full page']);
    expect(useCases['ReportForm'], ['Form', 'Sent']);
    expect(useCases['BlockConfirmation'], ['Confirm', 'Blocked']);
    expect(useCases['EventFilterContent'], ['Default']);
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');
        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(
            useCaseTypes['${component.name}/${useCase.name}'] ??
                families[component.name] ??
                Widget,
          ),
          findsOneWidget,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final role in ParticipantRole.values) {
      final name = role.name[0].toUpperCase() + role.name.substring(1);
      await pumpCatalogue(tester, '/?path=${path('ParticipantRow', name)}');
      expect(first<ParticipantRow>(tester).role, role, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(
      tester,
      '/?path=${path('ReliabilityCard', 'Restricted')}',
    );
    expect(
      first<ReliabilityCard>(tester).state,
      ReliabilityState.restricted,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('ProfileHeader', 'Own')}');
    expect(first<ProfileHeader>(tester).view, ProfileView.own);
  });

  testWidgets('the attendance checkbox reacts to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('ParticipantRow', 'Attendance')}',
    );
    expect(first<ParticipantRow>(tester).attended, isFalse);
    first<ParticipantRow>(tester).onAttendedChanged?.call(true);
    await tester.pump();
    expect(first<ParticipantRow>(tester).attended, isTrue);
  });

  testWidgets('events and places variants map to their properties', (
    tester,
  ) async {
    for (final status in EventCardStatus.values) {
      final name = status.name[0].toUpperCase() + status.name.substring(1);
      await pumpCatalogue(tester, '/?path=${path('EventCard', name)}');
      expect(first<EventCard>(tester).status, status, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(tester, '/?path=${path('LocationCard', 'Selected')}');
    expect(first<LocationCard>(tester).selected, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('PlaceRoute', 'Both')}');
    final both = first<PlaceRoute>(tester);
    expect(both.meetLabel, ProductEventsPlaces.meetLabel);
    expect(both.visitLabel, ProductEventsPlaces.visitLabel);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('QRCode', 'Inactive')}');
    expect(
      first<EventQrCode>(tester).state,
      QrCodeState.inactive,
    );
  });

  testWidgets('the Save toggle of the event card reacts to taps', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('EventCard', 'Available')}');
    expect(first<EventCard>(tester).saved, isFalse);
    await tester.tap(find.byType(DsToggleIconButton));
    await tester.pump();
    expect(first<EventCard>(tester).saved, isTrue);
  });

  testWidgets('messaging and account variants map to their properties', (
    tester,
  ) async {
    for (final type in NotificationType.values) {
      final name = type.name[0].toUpperCase() + type.name.substring(1);
      await pumpCatalogue(tester, '/?path=${path('NotificationItem', name)}');
      expect(first<NotificationItem>(tester).type, type, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(
      tester,
      '/?path=${path('MessageBubble', 'Outgoing Failed')}',
    );
    expect(
      first<MessageBubble>(tester).delivery,
      MessageDelivery.failed,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(
      tester,
      '/?path=${path('MessageComposer', 'Disabled')}',
    );
    expect(first<MessageComposer>(tester).enabled, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('AccountMenu', 'Signed Out')}');
    expect(first<AccountMenu>(tester).signedIn, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('OTPLimitDialog', 'Content')}');
    expect(
      first<OtpLimitDialog>(tester).layout,
      OtpLimitLayout.content,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(
      tester,
      '/?path=${path('BlockConfirmation', 'Blocked')}',
    );
    expect(
      first<BlockConfirmation>(tester).status,
      BlockStatus.blocked,
    );
  });

  testWidgets('the report form keeps the chosen reason', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('ReportForm', 'Form')}');
    expect(first<ReportForm>(tester).selectedReasonId, isNull);
    first<ReportForm>(tester).onReasonChanged('R1');
    await tester.pump();
    expect(first<ReportForm>(tester).selectedReasonId, 'R1');
  });

  testWidgets('the event filter content reacts to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('EventFilterContent', 'Default')}',
    );
    expect(first<EventFilterContent>(tester).selectedDateId, 'today');
    await tester.tap(find.text('Завтра'));
    await tester.pump();
    expect(first<EventFilterContent>(tester).selectedDateId, 'tomorrow');
  });
}
