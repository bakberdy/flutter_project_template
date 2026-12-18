import 'dart:convert';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The knobs and sample content shared by the data-display use cases.
/// Sample texts are catalogue content, not app text.
abstract final class DataDisplayKnobs {
  static const String name = 'Alex Morgan';
  static const String alt = 'Profile photo';
  static const String shortTitle = 'My profile';
  static const String longTitle =
      'Notifications about new orders near me and about changes to the '
      'orders I have placed';
  static const String description = 'Additional explanation';
  static const String value = 'English';
  static const String statusLabel = 'Pending';
  static const String longStatusLabel =
      'Waiting for the seller to confirm the order and review the request';
  static const String groupHeader = 'Settings';
  static const String groupFooter = 'An explanation of the settings group.';
  static const String loadMore = 'Show more';
  static const String loading = 'Loading more…';
  static const String error = 'Could not load the next page';
  static const String retry = 'Try again';
  static const String end = 'You have seen all items';
  static const String stackLabel = 'Sam, Taylor and 3 more';
  static const List<String> people = [
    'Sam Rivera',
    'Taylor Brooks',
    'Jordan Lee',
    'Casey Kim',
    'Alex Morgan',
    'Dana Cole',
    'Erin Walsh',
  ];

  /// List group rows: title and leading icon.
  static const List<(String, DsIcons)> rows = [
    ('My profile', DsIcons.person),
    ('My orders', DsIcons.plansOutline),
    ('Messages', DsIcons.chatsOutline),
    ('Categories', DsIcons.menu),
    ('Settings', DsIcons.settings),
  ];

  /// A 16 × 16 gradient PNG standing in for a profile photo.
  static final MemoryImage photo = MemoryImage(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAACIklEQVR42g3PoarAIBQA0Pdh'
      'L5vNRllaWFgawiu3CMMyg2ErIlhuEcSiweCKGP2itw844fz8sk7YS1llLC8sbSwcDIF5xaxh'
      'j2UG2ZWYqkx2BpP9/fzyTvhLeWU8LzxtPBwcgXvFreGP5Qb5lbiqXHYOk39g7WR96VrZmpc1'
      'bWs4VoTVq9Wa9bGrwfVKq6qr7CvM9QN7J/tL98r2vOxp28OxI+xe7dbsj90N7lfaVd1l32Hu'
      'HxCdiJeKykReRNpEOASC8EpYIx4rDIorCVWF7AKm+AB0Ai+FyiAvkDYIByCAV2ANPBYMwpVA'
      'VZAdYMIHzk7Ol56VnXk503aG40Q4vTqtOR97GjyvdKp6yn7CPD+gO9Ev1ZXpvOi06XBoBO2V'
      'tkY/VhvUV9Kqatk1TP2Bu5P7pXdld17utN3huBFur25r7sfeBu8r3arest8w7w+4TtxLXWUu'
      'Ly5tLhwOwXnlrHGPdQbdlZyqTnYH030AO8GXYmWYF0wbhgMR0Cu0Bh+LBvFKqCrKjjDxA7GT'
      '+NJYWcxLTFsMR0SIXkVr4mOjwXilqGqUPcKMHyidlJeWykpeStpKOApC8apYUx5bDJYrFVWL'
      '7AVm+UDrpL20Vdby0tLWwtEQmlfNmvbYZrBdqanaZG8w2wdGJ+Olo7KRl5G2EY6BMLwa1ozH'
      'DoPjSkPVIfuAOT4wO5kvnZXNvMy0zXDMb+fVtGY+dhqcV5qqTtknzPn3D4D1v5AoPjEpAAAA'
      'AElFTkSuQmCC',
    ),
  );

  /// Bytes no codec can decode: `Status=Error` of `Shared/Image`.
  static final MemoryImage broken = MemoryImage(
    Uint8List.fromList(const [0, 1, 2, 3]),
  );

  static const String imageAlt = 'Cover image';
  static const String imageError = 'Could not load';
  static const String galleryEmpty = 'No photos yet';
  static const String galleryError = 'Could not load photos';
  static const String accordionTitle = 'How does this service work?';
  static const String accordionAnswer =
      'You find an item in the feed, place an order and receive it at the '
      'agreed time and place.';

  /// Accordion list questions.
  static const List<String> questions = [
    'How does this service work?',
    'Can I change the settings?',
    'Where are my saved items?',
    'How do I undo an action?',
    'How do I contact support?',
  ];

  /// The image ratio.
  static DsImageRatio imageRatio(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Ratio',
        options: DsImageRatio.values,
        labelBuilder: (value) => switch (value) {
          DsImageRatio.square => '1:1',
          DsImageRatio.fourThree => '4:3',
          DsImageRatio.sixteenNine => '16:9',
          DsImageRatio.threeTwo => '3:2',
        },
      );

  /// Number of photos given to the gallery.
  static int photoCount(BuildContext context) => context.knobs.object.dropdown(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Photos',
    options: const [1, 2, 3, 4, 5],
    initialOption: 4,
    labelBuilder: (value) => '$value',
  );

  /// Short or long text, for a `Label length` knob.
  static String text(BuildContext context, String short, String long) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Text length',
        options: [short, long],
        labelBuilder: (value) => value == short ? 'Short' : 'Long',
      );

  static bool flag(
    BuildContext context,
    String label, {
    bool initialValue = false,
  }) => context.knobs.boolean(label: label, initialValue: initialValue);

  /// The avatar size.
  static DsAvatarSize avatarSize(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Size',
        options: DsAvatarSize.values,
        initialOption: DsAvatarSize.extraLarge,
        labelBuilder: (value) => value.name,
      );

  /// The badge size.
  static DsBadgeSize badgeSize(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Size',
        options: DsBadgeSize.values,
        initialOption: DsBadgeSize.medium,
        labelBuilder: (value) => value.name,
      );

  /// The badge tone.
  static DsBadgeTone badgeTone(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Tone',
        options: DsBadgeTone.values,
        initialOption: DsBadgeTone.error,
        labelBuilder: (value) => value.name,
      );

  /// The badge count, including a capped one.
  static int badgeCount(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Count',
    options: const [3, 42, 120, 0],
    labelBuilder: (value) => '$value',
  );

  /// The tone of a settings row and of a list action.
  static DsActionTone tone(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Tone',
        options: DsActionTone.values,
        labelBuilder: (value) => value.name,
      );

  /// Number of rows, `Show Row 2`–`Show Row 5`.
  static int rowCount(BuildContext context) => context.knobs.object.dropdown(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Rows',
    options: const [1, 2, 3, 4, 5],
    initialOption: 4,
    labelBuilder: (value) => '$value',
  );

  /// Number of people given to the avatar stack.
  static int peopleCount(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'People',
        options: const [2, 3, 5, 7],
        initialOption: 7,
        labelBuilder: (value) => '$value',
      );
}
