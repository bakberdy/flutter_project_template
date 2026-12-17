import 'dart:convert';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The knobs and sample content shared by the data-display use cases.
/// Sample texts are catalogue content, not app text.
abstract final class DataDisplayKnobs {
  static const String name = 'Бакберди Есентай';
  static const String alt = 'Фото профиля';
  static const String shortTitle = 'Мой профиль';
  static const String longTitle =
      'Уведомления о новых встречах рядом со мной и об изменениях в '
      'расписании встреч, на которые я записан';
  static const String description = 'Дополнительное пояснение';
  static const String value = 'Русский';
  static const String statusLabel = 'Ожидает';
  static const String longStatusLabel =
      'Ожидает подтверждения организатора встречи и проверки заявки';
  static const String groupHeader = 'Настройки';
  static const String groupFooter = 'Пояснение к группе настроек.';
  static const String loadMore = 'Показать ещё';
  static const String loading = 'Загружаем ещё…';
  static const String error = 'Не удалось загрузить следующую страницу';
  static const String retry = 'Попробовать снова';
  static const String end = 'Ты посмотрел все встречи';
  static const String stackLabel = 'Айгерим, Санжар и ещё 3';
  static const List<String> people = [
    'Айгерим Касымова',
    'Санжар Абенов',
    'Жанна Маратова',
    'Тимур Ахметов',
    'Бакберди Есентай',
    'Дана Серикова',
    'Ерлан Нурланов',
  ];

  /// Figma `Shared/ListGroup` rows: title and leading icon.
  static const List<(String, DsIcons)> rows = [
    ('Мой профиль', DsIcons.person),
    ('Мои планы', DsIcons.plansOutline),
    ('Сообщения', DsIcons.chatsOutline),
    ('Категории', DsIcons.menu),
    ('Настройки', DsIcons.settings),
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

  static const String imageAlt = 'Обложка встречи';
  static const String imageError = 'Не удалось загрузить';
  static const String galleryEmpty = 'Пока нет фотографий';
  static const String galleryError = 'Не удалось загрузить фотографии';
  static const String accordionTitle = 'Как работает этот сервис?';
  static const String accordionAnswer =
      'Ты находишь встречу в ленте, записываешься и приходишь в назначенное '
      'время и место.';

  /// Figma `Shared/AccordionList` questions.
  static const List<String> questions = [
    'Как работает этот сервис?',
    'Можно ли изменить настройки?',
    'Где найти сохранённые данные?',
    'Как отменить действие?',
    'Как связаться с поддержкой?',
  ];

  /// Figma `Ratio` of `Shared/Image`.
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

  /// Figma `Size` of `Shared/Avatar`.
  static DsAvatarSize avatarSize(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Size',
        options: DsAvatarSize.values,
        initialOption: DsAvatarSize.extraLarge,
        labelBuilder: (value) => value.name,
      );

  /// Figma `Size` of `Shared/Badge`.
  static DsBadgeSize badgeSize(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Size',
        options: DsBadgeSize.values,
        initialOption: DsBadgeSize.medium,
        labelBuilder: (value) => value.name,
      );

  /// Figma `Tone` of `Shared/Badge`.
  static DsBadgeTone badgeTone(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Tone',
        options: DsBadgeTone.values,
        initialOption: DsBadgeTone.error,
        labelBuilder: (value) => value.name,
      );

  /// Figma `Count` of `Shared/Badge`, including a capped one.
  static int badgeCount(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Count',
    options: const [3, 42, 120, 0],
    labelBuilder: (value) => '$value',
  );

  /// Figma `Tone` of `Shared/ListItem/Settings` and `Shared/ListAction`.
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
