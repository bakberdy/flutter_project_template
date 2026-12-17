import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The description sheet of a photo (BRQ-02 S9 step 4, R12): one field of up
/// to 120 characters and "Save". Save shows its loading state while the
/// description is saved, then the sheet closes; a failure keeps the sheet
/// and the text. `bloc` is the photos bloc of the profile: the sheet lives
/// above the root navigator, outside the provider of the profile.
abstract final class PhotoDescriptionSheet {
  static Future<void> show(
    BuildContext context, {
    required ProfilePhotosBloc bloc,
    required String mediaId,
    required String? current,
    required String title,
  }) => DsBottomSheet.show<void>(
    context,
    useRootNavigator: true,
    builder: (sheetContext) => BlocProvider.value(
      value: bloc,
      child: _DescriptionContent(
        mediaId: mediaId,
        title: title,
        current: current,
      ),
    ),
  );
}

class _DescriptionContent extends StatefulWidget {
  const _DescriptionContent({
    required this.mediaId,
    required this.title,
    required this.current,
  });

  final String mediaId;
  final String title;
  final String? current;

  @override
  State<_DescriptionContent> createState() => _DescriptionContentState();
}

class _DescriptionContentState extends State<_DescriptionContent> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.current,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ProfilePhotosBloc, ProfilePhotosState>(
      listenWhen: (previous, current) =>
          previous.outcomeSerial != current.outcomeSerial &&
          current.outcome is PhotoDescribed,
      listener: (context, state) => Navigator.of(context).pop(),
      builder: (context, state) => DsBottomSheet<void>(
        title: widget.title,
        primaryAction: DsOverlayAction<void>(
          label: l10n.photoDescriptionSave,
          // The sheet closes when the description is saved.
          closes: false,
          loading: state.describing,
          onPressed: () => context.read<ProfilePhotosBloc>().add(
            ProfilePhotosEvent.describeRequested(
              mediaId: widget.mediaId,
              text: _controller.text,
            ),
          ),
        ),
        child: DsTextField(
          label: l10n.photoDescriptionLabel,
          controller: _controller,
          helperText: l10n.photoDescriptionHelper(
            DescribePhotoUseCase.maxLength,
          ),
          maxLength: DescribePhotoUseCase.maxLength,
          showCounter: true,
          autofocus: true,
          availability: state.describing
              ? DsFieldAvailability.disabled
              : DsFieldAvailability.enabled,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }
}
