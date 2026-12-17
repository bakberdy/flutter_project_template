import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('AdminSection', () {
    test('super admin and admin see every section', () {
      expect(
        AdminSection.forRole(AdminStaffRole.superAdmin),
        AdminSection.values,
      );
      expect(AdminSection.forRole(AdminStaffRole.admin), AdminSection.values);
    });

    test('moderator sees metrics', () {
      expect(
        AdminSection.forRole(AdminStaffRole.moderator),
        contains(AdminSection.metrics),
      );
    });

    test('support does not see metrics (Q-ADMIN-SUPPORT-1)', () {
      final support = AdminSection.forRole(AdminStaffRole.support);

      expect(support, isNot(contains(AdminSection.metrics)));
      expect(support, contains(AdminSection.moderation));
      expect(support, contains(AdminSection.compliance));
    });

    test('finds a section by its path segment', () {
      expect(AdminSection.fromSegment('places'), AdminSection.places);
      expect(AdminSection.fromSegment('nothing'), isNull);
      expect(AdminSection.fromSegment(null), isNull);
    });

    test('segments are unique', () {
      final segments = AdminSection.values.map((s) => s.segment).toSet();

      expect(segments, hasLength(AdminSection.values.length));
    });
  });

  group('AdminSectionBadges', () {
    test('has no count until one is set and hides zero', () {
      final badges = AdminSectionBadges();

      expect(badges.countOf(AdminSection.moderation), isNull);
      badges.setCount(AdminSection.moderation, 0);
      expect(badges.countOf(AdminSection.moderation), isNull);
      badges.setCount(AdminSection.moderation, 4);
      expect(badges.countOf(AdminSection.moderation), 4);
      badges.setCount(AdminSection.moderation, null);
      expect(badges.countOf(AdminSection.moderation), isNull);
    });

    test('notifies only on a change', () {
      final badges = AdminSectionBadges();
      var notified = 0;
      badges.changes.addListener(() => notified++);
      badges
        ..setCount(AdminSection.moderation, 2)
        ..setCount(AdminSection.moderation, 2)
        ..setCount(AdminSection.users, null)
        ..setCount(AdminSection.moderation, null);

      expect(notified, 2);
    });
  });
}
