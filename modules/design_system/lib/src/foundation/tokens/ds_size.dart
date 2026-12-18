import 'dart:ui' show Size;

/// Layer 2. Sizes in dp from the "Size Usage" rules and from the base
/// components of the design file.
abstract final class DsSize {
  /// Minimum touch target.
  static const double touchTargetMobile = 48;

  /// Inside cards, rows and toolbars.
  static const double buttonSmall = 40;

  /// Main action of a screen.
  static const double buttonMedium = 48;

  /// Showcase only.
  static const double buttonLarge = 64;

  static const double listItem56 = 56;

  static const double avatar32 = 32;
  static const double avatar40 = 40;
  static const double avatar56 = 56;
  static const double avatar80 = 80;

  /// The only icon size in Figma (`Shared/Icon/*`, 24×24 grid).
  static const double icon = 24;

  static const double referenceWidthMobile = 440;

  /// `Shared/TextField/*/Medium` control height: as `Button/Medium`.
  static const double textFieldMedium = 48;

  /// `Shared/Chip/*` height.
  static const double chip = 32;

  /// `Mobile/AppBar/Compact` height.
  static const double appBarCompact = 52;

  /// `Snackbar` single-line height.
  static const double snackbar = 48;

  /// `Shared/NavigationItem` vertical indicator.
  static const double navigationIndicatorWidth = 56;
  static const double navigationIndicatorHeight = 32;

  /// Minimum width of a `Shared/NavigationItem` in the vertical layout.
  static const double navigationItemMinWidth = 80;

  /// `Mobile/BottomSheet` drag handle.
  static const double dragHandleWidth = 32;
  static const double dragHandleHeight = 4;

  /// `Shared/Progress` linear track height.
  static const double progressLinear = 8;

  /// `Shared/Button/*` minimum width.
  static const double buttonMinWidth = 64;

  /// `Shared/FAB` container height, and width of the Regular type.
  static const double fab = 56;

  /// `Shared/Button/Apple`, `Shared/Button/Google` minimum width.
  static const double brandButtonMinWidth = 140;

  /// `Shared/Button/Google` logo.
  static const double googleLogo = 20;

  /// Small glyph, `Shared/Link` external icon.
  static const double iconSmall = 16;

  /// `.Shared/Internal/Spinner` diameter.
  static const double progressCircular = 20;

  /// `.Shared/Internal/Spinner` ring width: the 20 dp arc with a 0.75 inner
  /// radius ratio.
  static const double progressCircularStroke = 2.5;

  /// `Shared/TextField/*/Compact` control height: as `Button/Small`.
  static const double textFieldCompact = 40;

  /// `Shared/TextArea` control minimum height.
  static const double textAreaMin = 128;

  /// Minimum width of a text entry root (`Shared/TextField/*`,
  /// `Shared/OTP/Input`).
  static const double fieldMinWidth = 280;

  /// Maximum field width.
  static const double fieldMaxWidth = 840;

  /// Default width of a text entry root in an unbounded parent.
  static const double fieldDefaultWidth = 320;

  /// `Shared/NumberField` text column minimum width and value minimum width.
  static const double numberFieldTextMinWidth = 120;
  static const double numberFieldValueMinWidth = 32;

  /// `.Shared/Internal/OTPCell` height.
  static const double otpCell = 64;

  /// Default outline of controls, cards and dividers.
  static const double strokeDefault = 1;

  /// Checkbox, radio and switch outline; focused and error field border.
  static const double strokeEmphasized = 2;

  /// `Shared/Checkbox`, `Shared/Radio` indicator.
  static const double selectionIndicator = 24;

  /// `Shared/Checkbox` `Checked Mark` glyph.
  static const double checkboxMark = 18;

  /// `Shared/Checkbox` `Indeterminate Mark` bar.
  static const double checkboxDashWidth = 12;
  static const double checkboxDashHeight = 2;

  /// `Shared/Radio` `Selected Dot`.
  static const double radioDot = 12;

  /// `Shared/Switch` `Target` width (height is [touchTargetMobile]).
  static const double switchTarget = 64;

  /// `Shared/Switch` `Track`.
  static const double switchTrackWidth = 52;
  static const double switchTrackHeight = 32;

  /// `Shared/Switch` `Thumb` while Off and while On.
  static const double switchThumbOff = 16;
  static const double switchThumbOn = 24;

  /// `Shared/SegmentedControl` minimum width and `/Item` minimum width.
  static const double segmentedControlMinWidth = 240;
  static const double segmentMinWidth = 80;

  /// `Shared/Avatar` `Placeholder Icon` per size (Small, Medium, Large,
  /// Extra Large).
  static const double avatarIconSmall = 16;
  static const double avatarIconMedium = 20;
  static const double avatarIconLarge = 28;
  static const double avatarIconExtraLarge = 40;

  /// `Shared/Avatar` `Badge Slot`: Small and Medium, Large and Extra Large.
  static const double avatarBadgeSlotSmall = 12;
  static const double avatarBadgeSlotLarge = 16;

  /// `Shared/Badge` `Type=Dot` diameter and `Type=Count` minimum size, per
  /// `Size` (Small, Medium).
  static const double badgeDotSmall = 6;
  static const double badgeDotMedium = 8;
  static const double badgeCountSmall = 16;
  static const double badgeCountMedium = 24;

  /// `Shared/StatusLabel` minimum height.
  static const double statusLabelMinHeight = 32;

  /// `Shared/ListItem` minimum height.
  static const double listItemCompact = 48;

  /// `Shared/ListItem/Settings` `Leading` tile and its icon.
  static const double settingsLeading = 28;
  static const double settingsLeadingIcon = 20;

  /// `Shared/ListItem/Settings` `Leading` as a tonal tile (the profile
  /// menu): the rounded square that holds the icon.
  static const double settingsLeadingTile = 32;

  /// `Shared/ListItem/Settings` `Chevron` accessory.
  static const double settingsChevron = 20;

  /// `Shared/Gallery` `Layout=Grid` photo height.
  static const double galleryGridTile = 160;

  /// `Shared/Gallery` `Layout=Carousel` photo height.
  static const double galleryCarouselImage = 300;

  /// `Shared/Accordion` disclosure arrow.
  static const double accordionArrow = 20;

  /// `Shared/Container` and `Shared/Card` `Size=Regular` minimum width.
  static const double containerMinWidth = 240;

  /// `Shared/Divider` minimum width.
  static const double dividerMinWidth = 64;

  /// `Shared/Progress` `Type=Linear` Figma width, used where the width is
  /// unbounded.
  static const double progressLinearDefaultWidth = 320;

  /// `Shared/Banner` Figma width, used where the width is unbounded.
  static const double bannerDefaultWidth = 360;

  /// `Shared/Progress` `Type=Circular` diameter.
  static const double progressCircularIndicator = 48;

  /// `Shared/Progress` `Type=Circular` ring width: the 48 dp ring with a
  /// 0.82 inner radius ratio.
  static const double progressCircularIndicatorStroke = 4.32;

  /// `Shared/Skeleton` text bone height.
  static const double skeletonBone = 16;

  /// `Shared/Skeleton` `Type=Avatar` circle.
  static const double skeletonAvatar = 48;

  /// `Shared/Skeleton` `Type=Text` and `Type=Card` minimum width.
  static const double skeletonMinWidth = 280;

  /// `Shared/Skeleton` `Type=Card` media bone height and line widths.
  static const double skeletonCardMedia = 128;
  static const double skeletonCardLine = 280;
  static const double skeletonCardShortLine = 208;

  /// `Shared/Banner` `Icon Badge` and its icon.
  static const double bannerIconBadge = 24;
  static const double bannerIcon = 20;

  /// `Mobile/Snackbar` width limits.
  static const double snackbarMinWidth = 280;
  static const double snackbarMaxWidth = 720;

  /// `Mobile/Snackbar` `Message` minimum width before the action moves to
  /// its own row (`Layout=Stacked`).
  static const double snackbarMessageMinWidth = 160;

  /// `Snackbar` `Timer` bar height.
  static const double snackbarTimer = 2;

  /// `Shared/Illustration/Status` width (240 × 180) and its height ratio.
  static const double illustrationWidth = 240;
  static const double illustrationAspect = 0.75;

  /// `Shared/StateView` illustration width (160 × 120).
  static const double stateViewIllustrationWidth = 160;

  /// `Shared/StateView` Figma width, used where the width is unbounded.
  static const double stateViewDefaultWidth = 358;

  /// `Shared/AnswerPage` content and actions maximum width.
  static const double answerPageMaxWidth = 480;

  /// `Shared/AnswerPage` `Status=Loading` symbol and its icon.
  static const double answerPageStatusSymbol = 64;
  static const double answerPageStatusIcon = 56;

  /// `Mobile/BottomSheet` maximum width.
  static const double bottomSheetMaxWidth = 640;

  static const double dialogMinWidth = 280;

  /// `Mobile/PermissionDialog` width and icon.
  static const double permissionDialogWidth = 320;
  static const double permissionDialogIcon = 40;

  /// `Icon Badge` of the Alert types of `Mobile/BottomSheet` and
  /// `Dialog`, and its status icon.
  static const double overlayIconBadge = 64;
  static const double overlayStatusIcon = 28;

  static const double calendarDayHeight = 44;

  /// The `Today marker` dot of `.Shared/Internal/CalendarDay`.
  static const double calendarTodayMarker = 3;

  /// `Shared/DatePicker` and `Shared/DateRangePicker` `Layout=One Month`
  /// width (a month and padding 16 on both sides).
  static const double datePickerWidth = 392;

  /// `Shared/TimePicker` width.
  static const double timePickerWidth = 320;

  /// Image scale after a double tap in the image viewer (Figma gives no
  /// value).
  static const double imageViewerZoom = 2.5;

  /// Most an image viewer image can be pinched up to.
  static const double imageViewerMaxZoom = 4;

  /// Picker row of the `…/Picker` fields: the
  /// label column is at least 120 wide, the value at most 180, the pill at
  /// least 40 high with a 20 dp leading icon.
  static const double pickerRowLabelMinWidth = 120;
  static const double pickerRowValueMaxWidth = 180;
  static const double pickerRowPill = 40;
  static const double pickerRowIcon = 20;

  /// The least width the pill keeps beside the label; narrower rows put
  /// the pill under the label (no Figma value).
  static const double pickerRowPillMinWidth = 80;

  /// `Shared/Slider` and `Shared/RangeSlider`: track height, thumb at rest
  /// and while pressed (Figma `Interaction=Pressed`).
  static const double sliderTrack = 4;
  static const double sliderThumb = 24;
  static const double sliderThumbPressed = 28;

  /// Inner `Surface` stroke of the thumbs of the `Shared/RangeField`
  /// preview.
  static const double sliderPreviewThumbStroke = 3;

  /// `Shared/Tabs`: least width of the row and height of the selected
  /// tab's bottom indicator.
  static const double tabsMinWidth = 240;
  static const double tabIndicator = 2;

  /// Least label width a fixed tab keeps before it drops its icon (no
  /// Figma value).
  static const double tabLabelMinWidth = 48;

  /// Widest badge a fixed tab plans room for (a small '99+' count).
  static const double tabBadgeMaxWidth = 28;

  /// `Shared/NavigationItem` Vertical: offset of the dot badge from the
  /// top-start corner of the 56 × 32 indicator.
  static const double navigationBadgeOffsetX = 34;
  static const double navigationBadgeOffsetY = 4;

  /// `Shared/Stepper`: marker circle, check icon inside a done marker and
  /// connector thickness.
  static const double stepMarker = 32;
  static const double stepMarkerIcon = 20;
  static const double stepConnector = 2;

  /// `Shared/StepIndicator`: height of one progress segment.
  static const double stepIndicatorSegment = 4;

  /// Width the navigation parts fall back to inside an unbounded row
  /// (Tabs 390, Stepper 560, StepIndicator 358).
  static const double tabsDefaultWidth = 390;
  static const double stepperDefaultWidth = 560;
  static const double stepIndicatorDefaultWidth = 358;

  /// `Mobile/AppBar/Large` height: padding 8 + heading 48 + padding 16.
  static const double appBarLarge = 72;

  /// `Mobile/AppBar/Modal` height: padding 4 + button 48 + padding 4.
  static const double appBarModal = 56;

  /// Slot of the navigation button of `Mobile/AppBar/Compact`: padding 4 +
  /// icon button 48 + gap 4.
  static const double appBarLeadingWidth = 56;

  /// Largest text scale of the texts of every app bar (compact,
  /// large, modal), so the fixed Figma heights 52 / 72 / 56 never overflow:
  /// `headline/large` 40 × 1.2 fills the 48 heading row, a Medium button's
  /// `label/large` 20 × 1.2 + 24 padding fills 48. Material caps app-bar
  /// titles at 1.34 for the same reason; the app uses one lower cap for all
  /// three bars.
  static const double appBarMaxTextScale = 1.2;

  /// `Mobile/PhotoUpload` preview height.
  static const double photoUploadPreview = 184;

  /// `Shared/AttachmentCard` `Cover` height of `Type=Image`.
  static const double attachmentCardCover = 160;

  /// Width `Mobile/PhotoUpload` and `Mobile/Pagination` fall back to inside
  /// an unbounded row (Figma 408: the 440 reference width minus 16 sides).
  static const double scaffoldDefaultWidth = 408;

  /// Bottom navigation frame height with the raised ⊕.
  static const double bottomNavigationHeight = 108;

  /// Height of the bottom navigation bar (without the bump); its corners are
  /// Corner/ExtraLarge.
  static const double bottomNavigationBarHeight = 80;

  /// Smallest and largest width of the bottom navigation.
  static const double bottomNavigationMinWidth = 288;
  static const double bottomNavigationMaxWidth = 480;

  /// Width of the bump of the bottom navigation.
  static const double bottomNavigationBumpWidth = 136;

  /// Height of the row of destinations of the bottom navigation.
  static const double bottomNavigationItemsHeight = 64;

  /// Width kept free for ⊕ between the destinations.
  static const double bottomNavigationCreateSlot = 72;

  /// Diameter of the raised ⊕ of the bottom navigation.
  static const double bottomNavigationCreateButton = 64;

  /// `Add` glyph inside the raised ⊕.
  static const double bottomNavigationCreateIcon = 28;

  /// Top of the raised ⊕ in the 108 high frame.
  static const double bottomNavigationCreateTop = 4;

  /// Top of the ⊕ label in the 108 high frame.
  static const double bottomNavigationCreateLabelTop = 78;

  /// Largest text scale of the bottom navigation, whose slots share the
  /// screen width; system tab bars stop growing too.
  static const double bottomNavigationMaxTextScale = 1.3;

  /// Place glyph of a header.
  static const double headerCityIcon = 20;

  /// Width of product rows and blocks; used only when the parent gives no
  /// width.
  static const double productListWidth = 408;

  /// Width ÷ height of the cover of a profile header: 3 : 1.
  static const double profileCoverAspect = 3;

  /// `Surface` ring around the Extra Large avatar of a profile header.
  static const double profileAvatarRing = 88;

  /// How far the avatar ring reaches up into the cover, as a share of the
  /// cover height.
  static const double profileAvatarOverlapShare = 0.2;

  /// Camera badge on the avatar of a profile header (own view).
  static const double profileCameraBadge = 28;

  /// Frame size of the default cover art.
  static const Size coverArt = Size(440, 200);

  /// Fallback width of wide product panels.
  static const double productPanelWidth = 560;

  /// Fallback width of product overlay contents laid in a 440 sheet with a
  /// 24 padding.
  static const double productSheetWidth = 392;

  /// Welcome art frame of a sign-in screen.
  static const Size authHero = Size(392, 340);
}
