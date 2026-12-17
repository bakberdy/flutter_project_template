import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show TargetPlatform;

/// Layer 2. Sizes in dp from the Figma "Size Usage" rules and from the
/// base components on pages 00–03 of the Figma file.
abstract final class DsSize {
  /// Minimum touch target on mobile.
  static const double touchTargetMobile = 48;

  /// Minimum pointer target on web and desktop.
  static const double touchTargetWeb = 24;

  /// Figma Global Rules 12, A4: the minimum target of [platform]. Touch
  /// platforms (Android, iOS, Fuchsia, also in a mobile browser) take
  /// [touchTargetMobile]; pointer platforms (macOS, Windows, Linux, the Web
  /// Admin) take [touchTargetWeb] (WCAG 2.2 SC 2.5.8).
  static double touchTargetFor(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => touchTargetMobile,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => touchTargetWeb,
  };

  /// Inside cards, rows and toolbars.
  static const double buttonSmall = 40;

  /// Main action of a screen.
  static const double buttonMedium = 48;

  /// Showcase only.
  static const double buttonLarge = 64;

  static const double listItem56 = 56;
  static const double listItem72 = 72;
  static const double listItem88 = 88;

  static const double avatar32 = 32;
  static const double avatar40 = 40;
  static const double avatar56 = 56;
  static const double avatar80 = 80;

  /// The only icon size in Figma (`Shared/Icon/*`, 24×24 grid).
  static const double icon = 24;

  static const double referenceWidthMobile = 440;
  static const double referenceWidthDesktop = 1440;

  /// Width of the public web header and footer in Figma
  /// (`Product/Desktop/Header`, `Product/Desktop/Footer`): the 1280 page
  /// container of the web.
  static const double referenceWidthWeb = 1280;

  /// `Shared/TextField/*/Medium` control height: as `Button/Medium`.
  static const double textFieldMedium = 48;

  /// `Shared/Chip/*` height.
  static const double chip = 32;

  /// `Mobile/AppBar/Compact` height.
  static const double appBarCompact = 52;

  /// `Mobile/Snackbar`, `Desktop/Snackbar` single-line height.
  static const double snackbar = 48;

  /// `Shared/NavigationItem` vertical indicator.
  static const double navigationIndicatorWidth = 56;
  static const double navigationIndicatorHeight = 32;

  /// `Desktop/NavigationRail` width.
  static const double navigationRail = 80;

  /// `Mobile/BottomSheet` drag handle.
  static const double dragHandleWidth = 32;
  static const double dragHandleHeight = 4;

  /// `Shared/Progress` linear track height.
  static const double progressLinear = 8;

  /// `Desktop/Table` header and data row heights.
  static const double tableHeaderRow = 56;
  static const double tableRow = 64;

  /// `Desktop/Table` bulk bar minimum height (draft A, compact bar).
  static const double tableBulkBar = 56;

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

  /// Large glyph: the heading icon of
  /// `Product/Shared/AttendanceConfirmation`.
  static const double iconLarge = 32;

  /// `.Shared/Internal/Spinner` diameter.
  static const double progressCircular = 20;

  /// `.Shared/Internal/Spinner` ring width: the 20 dp arc with a 0.75 inner
  /// radius ratio.
  static const double progressCircularStroke = 2.5;

  /// `Shared/TextField/*/Compact` control height: as `Button/Small`.
  static const double textFieldCompact = 40;

  /// `Shared/TextArea` control minimum height.
  static const double textAreaMin = 128;

  /// Text entry root width limits and Figma default width
  /// (`Shared/TextField/*`, `Shared/OTP/Input`).
  static const double fieldMinWidth = 280;
  static const double fieldMaxWidth = 840;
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

  /// `Shared/ListItem` (desktop) minimum height.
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

  /// Window width from which the expanded (desktop) layouts apply; Figma
  /// Global Rules breakpoints 600 / 840 / 1200.
  static const double breakpointExpanded = 840;

  /// Window or layout width from which the Medium layouts apply (Global
  /// Rules Compact < 600); [paginationStackBreakpoint] is this value.
  static const double breakpointMedium = 600;

  /// Layout width from which the full desktop layout applies (Foundations
  /// Desktop ≥ 1200: 12 columns, margin 32, Sidebar instead of Rail); the
  /// same 1200 as [pageContainerStandard], which is defined from it.
  static const double breakpointLarge = 1200;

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
  static const double snackbarMinWidthMobile = 280;
  static const double snackbarMaxWidthMobile = 720;

  /// `Desktop/Snackbar` width limits.
  static const double snackbarMinWidthDesktop = 344;
  static const double snackbarMaxWidthDesktop = 560;

  /// `Mobile/Snackbar` `Message` minimum width before the action moves to
  /// its own row (`Layout=Stacked`).
  static const double snackbarMessageMinWidth = 160;

  /// `Mobile/Snackbar`, `Desktop/Snackbar` `Timer` bar height.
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

  /// `Shared/Menu` Actions / Selection width range.
  static const double menuMinWidth = 256;
  static const double menuMaxWidth = 480;

  /// `Shared/Popover` `Anchor pointer` (along the edge × away from it).
  static const double popoverArrowWidth = 16;
  static const double popoverArrowHeight = 8;

  /// `Desktop/Tooltip` width range.
  static const double tooltipMinWidth = 64;
  static const double tooltipMaxWidth = 320;

  /// `Mobile/BottomSheet` maximum width.
  static const double bottomSheetMaxWidth = 640;

  /// `Desktop/Dialog` widths: Standard maximum, Alert maximum, minimum.
  static const double dialogMaxWidth = 560;
  static const double dialogAlertMaxWidth = 400;
  static const double dialogMinWidth = 280;

  /// `Desktop/Drawer` width.
  static const double drawerWidth = 480;

  /// `Mobile/PermissionDialog` width and icon.
  static const double permissionDialogWidth = 320;
  static const double permissionDialogIcon = 40;

  /// `Icon Badge` of the Alert types of `Mobile/BottomSheet` and
  /// `Desktop/Dialog`, and its status icon.
  static const double overlayIconBadge = 64;
  static const double overlayStatusIcon = 28;

  /// `Shared/Popover` width: the most a popover with text content takes.
  static const double popoverMaxWidth = 320;

  /// `Shared/DatePicker` / `Shared/DateRangePicker`: one month column and
  /// the height of a `.Shared/Internal/CalendarDay` row.
  static const double calendarMonthWidth = 360;
  static const double calendarDayHeight = 44;

  /// The `Today marker` dot of `.Shared/Internal/CalendarDay`.
  static const double calendarTodayMarker = 3;

  /// `Shared/DatePicker` and `Shared/DateRangePicker` `Layout=One Month`
  /// width (a month and padding 16 on both sides).
  static const double datePickerWidth = 392;

  /// `Shared/DateRangePicker` `Layout=Two Months` width.
  static const double dateRangePickerTwoMonthsWidth = 776;

  /// `Shared/TimePicker` width.
  static const double timePickerWidth = 320;

  /// `Desktop/ImageViewer` width.
  static const double imageViewerMaxWidth = 1040;

  /// Image scale after a double tap in the image viewer (Figma gives no
  /// value).
  static const double imageViewerZoom = 2.5;

  /// Most an image viewer image can be pinched up to.
  static const double imageViewerMaxZoom = 4;

  /// Picker row of the `…/Picker` fields (Figma rule 11.11.2026): the
  /// label column is at least 120 wide, the value at most 180, the pill at
  /// least 40 high with a 20 dp leading icon.
  static const double pickerRowLabelMinWidth = 120;
  static const double pickerRowValueMaxWidth = 180;
  static const double pickerRowPill = 40;
  static const double pickerRowIcon = 20;

  /// The least width the pill keeps beside the label; narrower rows put
  /// the pill under the label (no Figma value).
  static const double pickerRowPillMinWidth = 80;

  /// Width of the list a picker row opens under its pill.
  static const double pickerListWidth = 280;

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

  /// `Shared/NavigationItem` Horizontal: end padding that keeps the label
  /// clear of the count badge, and the badge's distance from the end.
  static const double navigationItemEndInset = 40;
  static const double navigationItemBadgeInset = 12;

  /// `Shared/NavigationItem` Vertical: offset of the dot badge from the
  /// top-start corner of the 56 × 32 indicator.
  static const double navigationBadgeOffsetX = 34;
  static const double navigationBadgeOffsetY = 4;

  /// `Shared/Breadcrumbs`: the `Arrow Forward` separator.
  static const double breadcrumbSeparator = 16;

  /// `Shared/Stepper`: marker circle, check icon inside a done marker and
  /// connector thickness.
  static const double stepMarker = 32;
  static const double stepMarkerIcon = 20;
  static const double stepConnector = 2;

  /// `Shared/StepIndicator`: height of one progress segment.
  static const double stepIndicatorSegment = 4;

  /// Width the navigation parts fall back to inside an unbounded row
  /// (Figma Tabs 390, horizontal NavigationItem 232, Stepper and
  /// Breadcrumbs 560,
  /// StepIndicator 358).
  static const double tabsDefaultWidth = 390;
  static const double navigationItemDefaultWidth = 232;
  static const double stepperDefaultWidth = 560;
  static const double breadcrumbsDefaultWidth = 560;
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

  /// `Desktop/Table` selection column width (`TableCell` Kind=Selection).
  static const double tableSelectionColumn = 56;

  /// `Desktop/Table` column width when the caller gives none (Figma
  /// `TableCell` Kind=Date).
  static const double tableColumnDefault = 200;

  /// `Desktop/TableHeader` date filter minimum width (Figma `DateField`).
  static const double tableFilterMinWidth = 256;

  /// Width kept for the `Desktop/TableHeader` Additional filters button
  /// when deciding whether the Regular filters row fits.
  static const double tableHeaderActionReserve = 160;

  /// `Desktop/TableHeader` date filter width (Figma `DateField` 288).
  static const double tableFilterWidth = 288;

  /// Width of `Desktop/Table` used where its width is unbounded (Figma
  /// Regular frame 1152).
  static const double tableDefaultWidth = 1152;

  /// Own width below which `Desktop/Pagination` stacks rows-per-page above
  /// the navigation and hides the page numbers: the Global Rules Compact
  /// limit, [breakpointMedium].
  static const double paginationStackBreakpoint = breakpointMedium;

  /// Width of the "…" between `Desktop/Pagination` page numbers.
  static const double paginationEllipsis = 24;

  /// `Desktop/FileUpload` Figma width, used where the width is unbounded.
  static const double fileUploadDefaultWidth = 358;

  /// `Desktop/PhotoUpload` Figma width, used where the width is unbounded.
  static const double desktopPhotoUploadDefaultWidth = 560;

  /// `Desktop/PageLayout` `Container=Reading` maximum width.
  static const double pageContainerReading = 720;

  /// `Desktop/PageLayout` `Container=Standard` maximum width (Foundations
  /// Standard 1200, equal to [breakpointLarge]).
  static const double pageContainerStandard = breakpointLarge;

  /// Width of the resize handle of `Desktop/SplitPane` (the 24 dp target
  /// between the panes) and of a resizable `Desktop/ResizablePanel` (on its
  /// resize edge).
  static const double resizeHandle = 24;

  /// `Desktop/SplitPane` Figma width, used where the width is unbounded.
  static const double splitPaneDefaultWidth = 900;

  /// Length of the grip drawn in the middle of a resize handle.
  static const double resizeGripLength = 48;

  /// Thickness of the grip of a resize handle.
  static const double resizeGripWidth = 2;

  /// Distance one arrow key moves a resize handle.
  static const double resizeKeyboardStep = 16;

  /// Default minimum width of a `Desktop/SplitPane` pane (half the Figma
  /// panel width; Figma gives none).
  static const double splitPaneMinPane = 240;

  /// Default minimum width of a resizable `Desktop/ResizablePanel` (half
  /// its Figma width; Figma gives none).
  static const double resizablePanelMinWidth = 240;

  /// Largest width of a resizable `Desktop/ResizablePanel` in an unbounded
  /// row without its own `maxWidth`: the Standard content width.
  static const double resizablePanelUnboundedMaxWidth = pageContainerStandard;

  /// `Desktop/ResizablePanel` Figma width: the initial width of a
  /// resizable panel and the width used where the width is unbounded.
  static const double resizablePanelDefaultWidth = 480;

  /// `Product/Mobile/BottomNavigation` frame height with the raised ⊕.
  static const double bottomNavigationHeight = 108;

  /// Height of the bar of `Product/Mobile/BottomNavigation` (without the
  /// bump); its corners are Corner/ExtraLarge.
  static const double bottomNavigationBarHeight = 80;

  /// Smallest and largest width of `Product/Mobile/BottomNavigation`.
  static const double bottomNavigationMinWidth = 288;
  static const double bottomNavigationMaxWidth = 480;

  /// Width of the bump of `Product/Mobile/BottomNavigation` (Figma vector).
  static const double bottomNavigationBumpWidth = 136;

  /// Height of the row of destinations of `Product/Mobile/BottomNavigation`.
  static const double bottomNavigationItemsHeight = 64;

  /// Width kept free for ⊕ between the destinations.
  static const double bottomNavigationCreateSlot = 72;

  /// Diameter of the raised ⊕ of `Product/Mobile/BottomNavigation`.
  static const double bottomNavigationCreateButton = 64;

  /// `Add` glyph inside the raised ⊕.
  static const double bottomNavigationCreateIcon = 28;

  /// Top of the raised ⊕ in the 108 high frame.
  static const double bottomNavigationCreateTop = 4;

  /// Top of the ⊕ label in the 108 high frame.
  static const double bottomNavigationCreateLabelTop = 78;

  /// Largest text scale of the bottom navigation, whose five slots share the
  /// screen width; system tab bars stop growing too.
  static const double bottomNavigationMaxTextScale = 1.3;

  /// `Product/Desktop/Sidebar` `Layout=Expanded` width.
  static const double sidebarExpandedWidth = 264;

  /// `Product/Desktop/Sidebar` `Layout=Compact` width.
  static const double sidebarCompactWidth = 88;

  /// `MapPin` glyph of the city in `Product/Mobile/Header`.
  static const double headerCityIcon = 20;

  /// Figma width of the product rows and blocks of page `04 — Product ·
  /// Shared` (`ParticipantRow`, `RequestRow`, `ProfileStats`,
  /// `AttendanceSummary`); used only when the parent gives no width.
  static const double productListWidth = 408;

  /// Figma width of the product cards of page `04 — Product · Shared`
  /// (`ReliabilityCard`); used only when the parent gives no width.
  static const double productCardWidth = 358;

  /// Height of a segment of `.Product/Shared/Internal/AttendanceMeter`.
  static const double attendanceMeterHeight = 8;

  /// Number of segments of `.Product/Shared/Internal/AttendanceMeter`.
  static const int attendanceMeterSegments = 10;

  /// Width ÷ height of the cover of `Product/Shared/ProfileHeader`: 3 : 1,
  /// the crop of BRQ-02 R12 (Figma draws 440 × 200).
  static const double profileCoverAspect = 3;

  /// `Surface` ring around the Extra Large avatar of
  /// `Product/Shared/ProfileHeader`.
  static const double profileAvatarRing = 88;

  /// How far the avatar ring of `Product/Shared/ProfileHeader` reaches up
  /// into the cover, as a share of the cover height (Figma 40 of 200).
  static const double profileAvatarOverlapShare = 0.2;

  /// Camera badge on the avatar of `Product/Shared/ProfileHeader` (own
  /// view).
  static const double profileCameraBadge = 28;

  /// Narrowest name column of `Product/Shared/ParticipantRow` beside the
  /// request actions; with less room the actions move under the name.
  static const double participantNameMinWidth = 96;

  /// Figma frame size of the default cover art (`Mountains`).
  static const Size coverArt = Size(440, 200);

  /// Media block of `Product/Shared/EventCard` (Corner/Medium): the width
  /// and the minimum height; it grows with a taller body.
  static const Size eventCardMedia = Size(96, 140);

  /// Height of the perforation row of `Product/Shared/EventCard` and the
  /// diameter of its two `Surface` notches.
  static const double ticketPerforation = 20;

  /// Distance of the perforation dashes of `Product/Shared/EventCard` from
  /// the card edges.
  static const double ticketDashInset = 14;

  /// Length of one dash, and of the gap after it, of the perforation of
  /// `Product/Shared/EventCard`.
  static const double ticketDash = 4;

  /// Height of the media of `Product/Shared/LocationCard`.
  static const double locationCardMedia = 112;

  /// Figma width of `Product/Shared/LocationCard`; used only when the parent
  /// gives no width.
  static const double locationCardWidth = 320;

  /// Figma width of `Product/Shared/LocationCard` as a tile of a horizontal
  /// row of places (the feed's «Популярные места»).
  static const double locationCardTileWidth = 176;

  /// Length of one dash of the divider of `Product/Shared/LocationCard`.
  static const double locationCardDash = 4;

  /// Gap between the dashes of the divider of `Product/Shared/LocationCard`.
  static const double locationCardDashGap = 6;

  /// Padding of the plate of `Product/Shared/QRCode` around the code.
  static const double qrPlatePadding = 32;

  /// Circle behind the glyph of a label of `Product/Shared/PlaceRoute`.
  static const double placeLabelMarker = 24;

  /// Fallback width of the wide product panels (`Product/Shared/
  /// NotificationItem`, `ReportForm`, `MessageComposer`; Figma 560).
  static const double productPanelWidth = 560;

  /// Fallback width of product overlay contents laid in a 440 sheet with a
  /// 24 padding (`Product/Shared/OTPLimitDialog`, Figma 392).
  static const double productSheetWidth = 392;

  /// Most a `Product/Shared/MessageBubble` takes (Figma 280).
  static const double messageBubbleMaxWidth = 280;

  /// `Product/Shared/AuthHero` art frame (Figma 392 × 340).
  static const Size authHero = Size(392, 340);

  /// `Status/Success` glyph of the sent `Product/Shared/ReportForm`.
  static const double reportSentIcon = 48;

  /// Figma width of `Product/Desktop/FilterPanel`; used only when the
  /// parent gives no width.
  static const double filterPanelDesktopWidth = 520;

  /// Figma width of `Product/Desktop/LocationPicker` (a dialog panel); used
  /// only when the parent gives no width.
  static const double locationPickerDesktopWidth = 960;

  /// Largest viewfinder of `Product/Mobile/QRScanner` (Figma 344 in a 440
  /// frame with 48 padding).
  static const double qrScannerFrameMax = 344;

  /// Stroke of the viewfinder of `Product/Mobile/QRScanner`.
  static const double qrScannerFrameStroke = 4;
}
