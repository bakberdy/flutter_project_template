import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/widgets.dart';
import 'package:shared/gen/assets.gen.dart';
import 'package:shared/src/common/presentation/illustrations/illustration_colors.dart';

/// The generic status scenes of the Figma file: one value per `Type`
/// of `Shared/Illustration/Status` (page `01 — Base · Shared`) that no single
/// feature owns, named after it in lowerCamelCase. The scenes that one
/// feature module shows alone (`Blocked` and `Deleting` in `client_profile`,
/// `Update Required` in `client_auth`) live in that module.
///
/// Pass a value to `DsStateView`, `DsAnswerPage` or `DsIllustration`
/// of the design system. The SVG files are unmodified Figma exports,
/// referenced through the generated `Assets` (flutter_gen). Their colours are
/// the Figma variables they are bound to ([IllustrationColors]); the design
/// system repaints them in the current theme.
enum StatusIllustration implements DsIllustrationArt {
  success('Success'),
  warning('Warning'),
  error('Error'),
  info('Info'),
  pending('Pending'),
  offline('Offline'),
  serverError('Server Error'),
  empty('Empty'),
  notFound('Not Found'),
  celebrate('Celebrate'),
  ageRestricted('Age Restricted'),
  inviteInvalid('Invite Invalid'),
  rateLimited('Rate Limited'),
  locationOff('Location Off'),
  cameraOff('Camera Off'),
  photosOff('Photos Off');

  const StatusIllustration(this.figmaType);

  static const _assets = $AssetsIllustrationsStatusGen();

  /// The Figma `Type` of the scene, for example `Server Error`.
  final String figmaType;

  @override
  String get assetPath => switch (this) {
    StatusIllustration.success => _assets.success,
    StatusIllustration.warning => _assets.warning,
    StatusIllustration.error => _assets.error,
    StatusIllustration.info => _assets.info,
    StatusIllustration.pending => _assets.pending,
    StatusIllustration.offline => _assets.offline,
    StatusIllustration.serverError => _assets.serverError,
    StatusIllustration.empty => _assets.empty,
    StatusIllustration.notFound => _assets.notFound,
    StatusIllustration.celebrate => _assets.celebrate,
    StatusIllustration.ageRestricted => _assets.ageRestricted,
    StatusIllustration.inviteInvalid => _assets.inviteInvalid,
    StatusIllustration.rateLimited => _assets.rateLimited,
    StatusIllustration.locationOff => _assets.locationOff,
    StatusIllustration.cameraOff => _assets.cameraOff,
    StatusIllustration.photosOff => _assets.photosOff,
  };

  @override
  Map<int, Color> colorsOf(BuildContext context) =>
      IllustrationColors.resolve(context);
}
