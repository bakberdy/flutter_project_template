import 'package:design_system/design_system.dart';

/// Icons shown on the first screen of the client app: the bottom navigation
/// (each tab outline and filled, and ⊕), the app bar leading buttons and the
/// city chip of the mobile header. `main` precaches them before `runApp`, so
/// they appear in the first frame (UX-DR12).
const clientFirstFrameIcons = <DsIcons>[
  DsIcons.feedOutline,
  DsIcons.feedFilled,
  DsIcons.plansOutline,
  DsIcons.plansFilled,
  DsIcons.add,
  DsIcons.bell,
  DsIcons.profileOutline,
  DsIcons.profileFilled,
  DsIcons.arrowBack,
  DsIcons.close,
  DsIcons.menu,
  DsIcons.mapPin,
];
