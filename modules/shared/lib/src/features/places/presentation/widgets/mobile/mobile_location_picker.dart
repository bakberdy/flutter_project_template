import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/places/presentation/widgets/common/internal/location_picker_layout.dart';
import 'package:shared/src/features/places/presentation/widgets/common/location_picker_status.dart';
import 'package:shared/src/features/places/presentation/widgets/common/location_picker_target.dart';

/// `Product/Mobile/LocationPicker`: the full-screen picker of the Event
/// Location or the Meeting Point in event creation (BRQ-04 S7, R6; BRQ-14
/// S3).
///
/// `Surface`, padding 16, column gap 24: header ([title] `title/large`,
/// Close), the optional target chips, the [search] slot with the [results]
/// (Search) or the chosen place (Selected),
/// `Shared/StateView` Error with Retry (Error), and the
/// actions stacked (gap 12): `Button/Outlined` Medium [cancelLabel] over
/// `Button/Primary` Medium [confirmLabel]. With a height bound the middle
/// scrolls between the fixed header and actions.
///
/// It is the body of a full-screen route the screen opens above the form
/// (an overlay, decision L6); the route owns the safe area and the
/// keyboard inset. The app computes no address here: the screen searches,
/// geocodes and decides the status.
class MobileLocationPicker extends StatelessWidget {
  const MobileLocationPicker({
    required this.title,
    required this.target,
    required this.status,
    required this.search,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.onConfirm,
    this.visitLabel,
    this.meetLabel,
    this.onTargetChanged,
    this.results,
    this.selectedLabel,
    this.selectedName,
    this.selectedAddress,
    this.errorTitle,
    this.errorMessage,
    this.retryLabel,
    this.onRetry,
    super.key,
  }) : assert(title != '', 'The picker needs a title'),
       assert(
         cancelLabel != '' && confirmLabel != '',
         'Cancel and Choose need labels: Cancel and Close are the way out',
       ),
       assert(
         onTargetChanged == null ||
             ((visitLabel ?? '') != '' && (meetLabel ?? '') != ''),
         'The target chips need visitLabel and meetLabel',
       ),
       assert(
         status != LocationPickerStatus.selected || (selectedName ?? '') != '',
         'Selected needs a selectedName',
       ),
       assert(
         status != LocationPickerStatus.error ||
             ((errorTitle ?? '') != '' && (errorMessage ?? '') != ''),
         'Error needs errorTitle and errorMessage',
       );

  /// For example «Выбрать место».
  final String title;
  final LocationPickerTarget target;
  final LocationPickerStatus status;

  /// The screen's place search for a typed query: an editable
  /// `DsCombobox` («Название или адрес») whose menu is the overlay of the
  /// matching catalog places and geocoded addresses, loading, empty and
  /// failure (decision L4). Shown in every status. The app geocodes nothing
  /// here.
  final Widget search;

  /// «Отмена»; Cancel and Close both call [onCancel].
  final String cancelLabel;
  final VoidCallback onCancel;

  /// «Выбрать это место» (BRQ-04 S7 step 4); enabled only in Selected with
  /// [onConfirm].
  final String confirmLabel;
  final VoidCallback? onConfirm;

  /// «Место активности» / «Точка сбора»: with [onTargetChanged] the two
  /// target chips show and switch the target (decision L5).
  final String? visitLabel;
  final String? meetLabel;
  final ValueChanged<LocationPickerTarget>? onTargetChanged;

  /// Search, before a query: the list under the field for browsing, for
  /// example the popular catalog places as `LocationCard`s grouped
  /// «Природа» / «Заведения» (BRQ-04 S7 step 1). Typed-query results go to
  /// the [search] overlay, not here; null shows no list.
  final Widget? results;

  /// Selected: «Выбранное место» (optional), the place [selectedName] and
  /// its [selectedAddress] (optional); announced as a live region. Empty
  /// texts hide like null (an empty name hides the block in release).
  final String? selectedLabel;
  final String? selectedName;
  final String? selectedAddress;

  /// Error: `Shared/StateView` Error texts (a live region) and the optional
  /// Retry; both texts empty hide it in release.
  final String? errorTitle;
  final String? errorMessage;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.dsColors.surface,
    child: Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: LocationPickerLayout(
        desktop: false,
        title: title,
        target: target,
        status: status,
        search: search,
        cancelLabel: cancelLabel,
        onCancel: onCancel,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        visitLabel: visitLabel,
        meetLabel: meetLabel,
        onTargetChanged: onTargetChanged,
        results: results,
        selectedLabel: selectedLabel,
        selectedName: selectedName,
        selectedAddress: selectedAddress,
        errorTitle: errorTitle,
        errorMessage: errorMessage,
        retryLabel: retryLabel,
        onRetry: onRetry,
      ),
    ),
  );
}
