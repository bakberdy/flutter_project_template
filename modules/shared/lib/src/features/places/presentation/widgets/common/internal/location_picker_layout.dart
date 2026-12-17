import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/illustrations/status_illustration.dart';
import 'package:shared/src/common/presentation/widgets/filter_option.dart';
import 'package:shared/src/common/presentation/widgets/internal/choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_actions.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_column.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_header.dart';
import 'package:shared/src/features/places/presentation/widgets/common/location_picker_status.dart';
import 'package:shared/src/features/places/presentation/widgets/common/location_picker_target.dart';

/// The body shared by `MobileLocationPicker` and
/// `DesktopLocationPicker`: header, target chips, the search column
/// (field, results or the selected place), the error, and the Cancel /
/// Choose actions, all in a column of gap 24. [desktop] puts the actions
/// side by side and uses a `headline/small` title. An empty selected name or empty error texts
/// hide their block (release fallback of the public asserts).
class LocationPickerLayout extends StatelessWidget {
  const LocationPickerLayout({
    required this.desktop,
    required this.title,
    required this.target,
    required this.status,
    required this.search,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.onConfirm,
    required this.visitLabel,
    required this.meetLabel,
    required this.onTargetChanged,
    required this.results,
    required this.selectedLabel,
    required this.selectedName,
    required this.selectedAddress,
    required this.errorTitle,
    required this.errorMessage,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final bool desktop;
  final String title;
  final LocationPickerTarget target;
  final LocationPickerStatus status;
  final Widget search;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String? visitLabel;
  final String? meetLabel;
  final ValueChanged<LocationPickerTarget>? onTargetChanged;
  final Widget? results;
  final String? selectedLabel;
  final String? selectedName;
  final String? selectedAddress;
  final String? errorTitle;
  final String? errorMessage;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = context.dsText;
    final onTargetChanged = this.onTargetChanged;
    final visitLabel = this.visitLabel ?? '';
    final meetLabel = this.meetLabel ?? '';
    return PanelColumn(
      gap: DsSpacing.spacing24,
      header: [
        PanelHeader(
          title: title,
          titleStyle: desktop ? text.headlineSmall : text.titleLarge,
          onClose: onCancel,
        ),
        if (onTargetChanged != null &&
            visitLabel.isNotEmpty &&
            meetLabel.isNotEmpty)
          _TargetChips(
            target: target,
            visitLabel: visitLabel,
            meetLabel: meetLabel,
            onChanged: onTargetChanged,
          ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing24,
        children: [
          _SearchColumn(layout: this),
          if (status == LocationPickerStatus.error) _Error(layout: this),
        ],
      ),
      footer: PanelActions(
        secondaryLabel: cancelLabel,
        onSecondary: onCancel,
        primaryLabel: confirmLabel,
        onPrimary: status == LocationPickerStatus.selected ? onConfirm : null,
        stacked: !desktop,
        gap: DsSpacing.spacing12,
      ),
    );
  }
}

/// «Место активности» / «Точка сбора» as `Shared/Chip/Choice`s (Figma
/// draws filter chips): one is always selected, a tap on the other switches
/// the target, a repeated tap does nothing; announced as one group named
/// by both labels.
class _TargetChips extends StatelessWidget {
  const _TargetChips({
    required this.target,
    required this.visitLabel,
    required this.meetLabel,
    required this.onChanged,
  });

  final LocationPickerTarget target;
  final String visitLabel;
  final String meetLabel;
  final ValueChanged<LocationPickerTarget> onChanged;

  @override
  Widget build(BuildContext context) => ChoiceChipWrap(
    semanticLabel: '$visitLabel / $meetLabel',
    options: [
      FilterOption(
        id: LocationPickerTarget.visit.name,
        label: visitLabel,
      ),
      FilterOption(
        id: LocationPickerTarget.meet.name,
        label: meetLabel,
      ),
    ],
    selectedId: target.name,
    onSelected: (id) => onChanged(LocationPickerTarget.values.byName(id)),
  );
}

/// The search field, then (Search) the caller's results or (Selected) the
/// chosen place; gap 16.
class _SearchColumn extends StatelessWidget {
  const _SearchColumn({required this.layout});

  final LocationPickerLayout layout;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final results = layout.results;
    final selectedLabel = layout.selectedLabel;
    final selectedName = layout.selectedName ?? '';
    final selectedAddress = layout.selectedAddress;
    final selected =
        layout.status == LocationPickerStatus.selected &&
        selectedName.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing16,
      children: [
        layout.search,
        if (layout.status == LocationPickerStatus.search && results != null)
          results,
        if (selected)
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing16,
              children: [
                if (selectedLabel != null && selectedLabel.isNotEmpty)
                  Text(
                    selectedLabel,
                    style: text.labelLarge?.copyWith(color: scheme.onSurface),
                  ),
                Text(
                  selectedName,
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                if (selectedAddress != null && selectedAddress.isNotEmpty)
                  Text(
                    selectedAddress,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// `Shared/StateView` Error with Retry, whose texts are a live region.
class _Error extends StatelessWidget {
  const _Error({required this.layout});

  final LocationPickerLayout layout;

  @override
  Widget build(BuildContext context) {
    final title = layout.errorTitle ?? '';
    final message = layout.errorMessage ?? '';
    if (title.isEmpty && message.isEmpty) return const SizedBox.shrink();
    final retryLabel = layout.retryLabel;
    final onRetry = layout.onRetry;
    final hasRetry =
        retryLabel != null && retryLabel.isNotEmpty && onRetry != null;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DsStateView(
        illustration: StatusIllustration.serverError,
        title: title,
        description: message,
        actionLabel: hasRetry ? retryLabel : null,
        onAction: hasRetry ? onRetry : null,
      ),
    );
  }
}
