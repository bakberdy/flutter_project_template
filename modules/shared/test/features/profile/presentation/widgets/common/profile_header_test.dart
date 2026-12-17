import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _name = 'Айдана К.';
const _meta =
    'Алматы · в ${BrandConfig.appName} 1 год 2 месяца · Русский, Қазақша';

ProfileHeader _other({
  ImageProvider? cover,
  VoidCallback? onBack,
  VoidCallback? onMore,
  String? commercial = 'Коммерческий',
}) => ProfileHeader(
  name: _name,
  meta: _meta,
  commercialLabel: commercial,
  cover: cover,
  coverAlt: 'Горы',
  onBack: onBack ?? () {},
  onMore: onMore ?? () {},
);

ProfileHeader _own({
  ImageProvider? cover,
  ProfileUpload upload = ProfileUpload.none,
  double? progress,
  VoidCallback? onCoverTap,
  VoidCallback? onAvatarTap,
  VoidCallback? onEdit,
  VoidCallback? onSettings,
}) => ProfileHeader(
  view: ProfileView.own,
  name: _name,
  meta: _meta,
  cover: cover,
  upload: upload,
  uploadProgress: progress,
  coverActionLabel: cover == null ? 'Добавить обложку' : 'Изменить обложку',
  onCoverTap: onCoverTap ?? () {},
  onAvatarTap: onAvatarTap ?? () {},
  editLabel: 'Редактировать',
  onEdit: onEdit ?? () {},
  onSettings: onSettings ?? () {},
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final header = find.byType(ProfileHeader);

  // BRQ-02 R12: the cover is 3 : 1; the ring reaches a fifth of it.
  const coverHeight = 440 / 3;
  const overlap = coverHeight * 0.2;
  const block = coverHeight + 88 - overlap;

  testWidgets('layout: 3 : 1 cover, ring 88 reaching a fifth into it', (
    tester,
  ) async {
    await pumpProduct(tester, _other(), width: 440);
    final origin = tester.getTopLeft(header);
    expect(
      tester.getSize(find.byType(DsCoverArt)),
      const Size(440, coverHeight),
    );
    final avatar = tester.getRect(find.byType(DsAvatar));
    expect(avatar.size, const Size(80, 80));
    expect(
      avatar.topLeft - origin,
      offsetMoreOrLessEquals(const Offset(16 + 4, coverHeight - overlap + 4)),
    );
    expect(
      tester.widget<DsAvatar>(find.byType(DsAvatar)).size,
      DsAvatarSize.extraLarge,
    );
    // Identity: 12 under the cover block, padding 16.
    expect(
      tester.getTopLeft(find.text(_name)) - origin,
      offsetMoreOrLessEquals(const Offset(16, block + 12)),
    );
    final name = tester.widget<Text>(find.text(_name));
    expect(name.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
    final meta = tester.widget<Text>(find.text(_meta));
    expect(meta.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(find.byType(DsStatusLabel), findsOneWidget);
  });

  testWidgets('other view: Back and More, no own actions', (tester) async {
    var back = 0;
    var more = 0;
    await pumpProduct(
      tester,
      _other(onBack: () => back++, onMore: () => more++),
      width: 440,
    );
    final buttons = tester
        .widgetList<DsIconButton>(find.byType(DsIconButton))
        .toList();
    expect(buttons.map((button) => button.icon), [
      DsIcons.arrowBack,
      DsIcons.moreVert,
    ]);
    expect(buttons.map((button) => button.type).toSet(), {
      DsButtonType.text,
    });
    expect(buttons.first.semanticLabel, 'Назад');
    await tester.tap(find.byType(DsIconButton).first);
    await tester.tap(find.byType(DsIconButton).last);
    expect((back, more), (1, 1));
    expect(find.byType(DsButton), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is DsIcon && widget.icon == DsIcons.camera,
      ),
      findsNothing,
    );
    // A photo cover makes the icon buttons Secondary.
    await pumpProduct(tester, _other(cover: testPhoto), width: 440);
    expect(
      tester
          .widgetList<DsIconButton>(find.byType(DsIconButton))
          .map((button) => button.type)
          .toSet(),
      {DsButtonType.secondary},
    );
  });

  testWidgets('own view: cover action, settings, camera badge, edit', (
    tester,
  ) async {
    var cover = 0;
    var avatar = 0;
    var edit = 0;
    var settings = 0;
    await pumpProduct(
      tester,
      _own(
        onCoverTap: () => cover++,
        onAvatarTap: () => avatar++,
        onEdit: () => edit++,
        onSettings: () => settings++,
      ),
      width: 440,
    );
    final coverAction = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Добавить обложку'),
    );
    expect(coverAction.type, DsButtonType.secondary);
    expect(coverAction.size, DsButtonSize.small);
    final editButton = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Редактировать'),
    );
    expect(editButton.type, DsButtonType.outlined);
    // Edit sits at the bottom end of the avatar row.
    expect(
      tester.getBottomRight(find.byWidget(editButton)),
      offsetMoreOrLessEquals(
        tester.getTopLeft(header) + const Offset(440 - 16, block),
      ),
    );
    final camera = find.byWidgetPredicate(
      (widget) => widget is DsIcon && widget.icon == DsIcons.camera,
    );
    expect(camera, findsOneWidget);
    await tester.tap(find.text('Добавить обложку'));
    await tester.tap(find.text('Редактировать'));
    await tester.tap(find.byType(DsIconButton));
    await tester.tap(find.byType(DsAvatar));
    await tester.tapAt(tester.getTopLeft(header) + const Offset(200, 90));
    expect((cover, avatar, edit, settings), (2, 1, 1, 1));
  });

  testWidgets('own view: the cover is pointer-only; one cover control', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _own(), width: 440);
    // The cover-action button is the only announced cover control.
    expect(find.bySemanticsLabel('Добавить обложку'), findsOneWidget);
    expect(find.bySemanticsLabel('Изменить обложку'), findsNothing);
    final avatar = tester.getSemantics(
      find.bySemanticsLabel(RegExp('АК|$_name')).first,
    );
    expect(avatar.hint, 'Изменить фото профиля');
    // The cover takes no keyboard focus.
    expect(
      find.descendant(
        of: find.byType(ExcludeFocus),
        matching: find.byType(DsPressable),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ExcludeFocus>(
            find
                .ancestor(
                  of: find.byType(DsCoverArt),
                  matching: find.byType(ExcludeFocus),
                )
                .first,
          )
          .excluding,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('a broken photo keeps the cover alt on the fallback art', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _other(cover: brokenPhoto), width: 440);
    expect(find.bySemanticsLabel('Горы'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('other view: the avatar opens the photo when asked to', (
    tester,
  ) async {
    var taps = 0;
    await pumpProduct(
      tester,
      ProfileHeader(
        name: _name,
        meta: _meta,
        onBack: () {},
        onAvatarTap: () => taps++,
      ),
      width: 440,
    );
    await tester.tap(find.byType(DsAvatar));
    expect(taps, 1);
    // No camera badge: the photo is only viewed.
    expect(
      find.byWidgetPredicate(
        (widget) => widget is DsIcon && widget.icon == DsIcons.camera,
      ),
      findsNothing,
    );
  });

  testWidgets('other view: the avatar is inert without a callback', (
    tester,
  ) async {
    await pumpProduct(tester, _other(), width: 440);
    expect(
      find.ancestor(
        of: find.byType(DsAvatar),
        matching: find.byType(DsPressable),
      ),
      findsNothing,
    );
  });

  testWidgets('upload avatar: loading avatar, no badge', (tester) async {
    var avatarTaps = 0;
    await pumpProduct(
      tester,
      _own(
        upload: ProfileUpload.avatar,
        progress: 0.4,
        onAvatarTap: () => avatarTaps++,
      ),
      width: 440,
    );
    final avatar = tester.widget<DsAvatar>(find.byType(DsAvatar));
    expect(avatar.loading, isTrue);
    expect(avatar.progress, 0.4);
    // The avatar is inert while it uploads.
    await tester.tap(find.byType(DsAvatar), warnIfMissed: false);
    expect(avatarTaps, 0);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is DsIcon && widget.icon == DsIcons.camera,
      ),
      findsNothing,
    );
  });

  testWidgets('upload cover: scrim, loading on the cover action', (
    tester,
  ) async {
    var coverTaps = 0;
    await pumpProduct(
      tester,
      _own(
        cover: testPhoto,
        upload: ProfileUpload.cover,
        progress: 0.6,
        onCoverTap: () => coverTaps++,
      ),
      width: 440,
    );
    // The cover is inert while it uploads.
    await tester.tapAt(tester.getTopLeft(header) + const Offset(200, 90));
    expect(coverTaps, 0);
    // The upload shows on the cover action, not as a bar on the cover.
    expect(find.byType(DsProgress), findsNothing);
    final action = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Изменить обложку'),
    );
    expect(action.loading, isTrue);
    await tester.tap(find.widgetWithText(DsButton, 'Изменить обложку'));
    expect(coverTaps, 0);
    final scrimColor = theme.colorScheme.scrim.withValues(
      alpha: DsState.overlayScrim,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == scrimColor,
      ),
      findsOneWidget,
    );
  });

  testWidgets('a broken cover photo falls back to the mountain art', (
    tester,
  ) async {
    await pumpProduct(tester, _other(cover: brokenPhoto), width: 440);
    expect(tester.takeException(), isNull);
    expect(find.byType(DsCoverArt), findsOneWidget);
  });

  testWidgets('other view ignores own-only parts; unbounded width 440', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const ProfileHeader(
        name: _name,
        upload: ProfileUpload.avatar,
        editLabel: 'Редактировать',
      ),
      width: null,
    );
    expect(find.byType(DsButton), findsNothing);
    expect(
      tester.widget<DsAvatar>(find.byType(DsAvatar)).loading,
      isFalse,
    );
    expect(tester.getSize(header).width, 440);
  });

  testWidgets('RTL: avatar at the start (right) edge, Edit at the end', (
    tester,
  ) async {
    await pumpProduct(tester, _own(), width: 440, direction: TextDirection.rtl);
    final box = tester.getRect(header);
    expect(tester.getRect(find.byType(DsAvatar)).right, box.right - 20);
    expect(
      tester.getRect(find.widgetWithText(DsButton, 'Редактировать')).left,
      box.left + 16,
    );
  });

  testWidgets('an empty commercial label hides like null', (tester) async {
    await pumpProduct(tester, _other(commercial: ''), width: 440);
    expect(find.byType(DsStatusLabel), findsNothing);
  });

  productGoldens(
    'profile_header',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        _other(),
        _own(),
        _own(cover: testPhoto, upload: ProfileUpload.cover, progress: 0.6),
      ],
    ),
    width: 440,
  );
}
