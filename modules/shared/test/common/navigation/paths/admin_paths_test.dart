import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('AdminModerationPaths', () {
    test('a case is below the moderation section', () {
      expect(AdminModerationPaths.caseOf('c1'), '/home/moderation/cases/c1');
      expect(
        AdminModerationPaths.casePage,
        '/home/${AdminSection.moderation.segment}/'
        '${AdminModerationPaths.caseSegment}',
      );
    });

    test('an id is encoded as one segment', () {
      expect(
        AdminModerationPaths.caseOf('a/b'),
        '/home/moderation/cases/a%2Fb',
      );
    });

    test('a case can open the action dialog', () {
      expect(
        AdminModerationPaths.caseOf('c1', applyAction: true),
        '/home/moderation/cases/c1?applyAction=true',
      );
    });

    test('the user action step carries the user id', () {
      expect(
        AdminModerationPaths.userActionOf('u 1'),
        '/home/moderation/user-action/u%201',
      );
    });
  });

  group('AdminUsersPaths', () {
    test('a profile is below the users section', () {
      expect(AdminUsersPaths.profileOf('u1'), '/home/users/profile/u1');
      expect(
        AdminUsersPaths.profilePage,
        '/home/${AdminSection.users.segment}/${AdminUsersPaths.profileSegment}',
      );
    });

    test('a profile opened from a case carries the case', () {
      expect(
        AdminUsersPaths.profileOf('u1', caseId: 'case 1'),
        '/home/users/profile/u1?caseId=case+1',
      );
    });
  });

  group('AdminEventsPaths', () {
    test('an event is below the events section', () {
      expect(AdminEventsPaths.eventOf('e-1'), '/home/events/e-1');
      expect(
        AdminEventsPaths.eventPage,
        '/home/${AdminSection.events.segment}/'
        '${AdminEventsPaths.eventSegment}',
      );
    });

    test('an event opened from a case carries the case', () {
      expect(
        AdminEventsPaths.eventOf('e-1', caseId: 'c-9'),
        '/home/events/e-1?caseId=c-9',
      );
    });
  });

  group('AdminCompliancePaths', () {
    test('an incident is below the compliance section', () {
      expect(
        AdminCompliancePaths.incidentOf('i 1'),
        '/home/compliance/incidents/i%201',
      );
      expect(
        AdminCompliancePaths.incidentPage,
        '/home/${AdminSection.compliance.segment}/'
        '${AdminCompliancePaths.incidentSegment}',
      );
    });
  });

  group('AdminAnalyticsPaths', () {
    test('the user counter is below the metrics section', () {
      expect(AdminAnalyticsPaths.userCounts, '/home/metrics/users');
      expect(
        AdminAnalyticsPaths.userCounts,
        '/home/${AdminSection.metrics.segment}/'
        '${AdminAnalyticsPaths.userCountsSegment}',
      );
    });
  });

  group('AdminPathOpener', () {
    testWidgets('the context extension opens a path through the provider', (
      tester,
    ) async {
      final opened = <String>[];
      late BuildContext inner;
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: AdminPathOpener(opened.add),
          child: Builder(
            builder: (context) {
              inner = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      inner.openAdminPath(AdminEventsPaths.eventOf('e-1'));
      await tester.pump();

      expect(opened, ['/home/events/e-1']);
    });
  });
}
