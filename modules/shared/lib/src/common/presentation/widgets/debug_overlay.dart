import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:inspector/inspector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/extensions/di_context_x.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:talker_flutter/talker_flutter.dart' show TalkerScreen;

/// The developer tools over an app: the Talker button, the widget inspector
/// and the flavor banner. Shown in a development flavor or a debug build.
class DebugOverlay extends StatefulWidget {
  const DebugOverlay({
    required this.navigatorKey,
    required this.child,
    required this.bannerColor,
    required this.environment,
    this.talkerEnabled = true,
    this.inspectorEnabled = true,
    this.debugMode = kDebugMode,
    super.key,
  });

  /// The app's navigator, which the Talker screen opens on: the overlay sits
  /// above it, so it cannot find it through its own context.
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;
  final Color bannerColor;
  final String environment;

  /// Whether the button that opens Talker is offered. Its screen can turn the
  /// log on, so a build without a log does not offer it.
  final bool talkerEnabled;

  /// Whether the widget inspector wraps [child].
  final bool inspectorEnabled;
  final bool debugMode;

  @override
  State<DebugOverlay> createState() => _DebugOverlayState();
}

class _DebugOverlayState extends State<DebugOverlay> {
  bool _talkerOpen = false;

  /// False until the first frame is laid out. A browser can give the view
  /// focus before that, and a focus search over a button without a size
  /// throws.
  bool _laidOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _laidOut = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDevelopment =
        widget.environment.trim().toLowerCase() == 'development';
    if (!isDevelopment && !widget.debugMode) {
      return widget.child;
    }

    return Stack(
      children: [
        if (widget.inspectorEnabled)
          // inspector still builds on the in-framework Material library.
          // ignore: deprecated_member_use, temporary bridge until inspector migrates to material_ui.
          MaterialUiCompatibilityBridge(
            child: Inspector(isEnabled: true, child: widget.child),
          )
        else
          widget.child,
        if (widget.talkerEnabled && !_talkerOpen)
          PositionedDirectional(
            bottom: DsSpacing.spacing20,
            end: DsSpacing.spacing20,
            child: ExcludeFocus(
              excluding: !_laidOut,
              child: DsButton(
                label: context.l10n.debugTalkerOpen,
                onPressed: _openTalker,
                size: DsButtonSize.small,
                expand: false,
              ),
            ),
          ),
        Align(
          alignment: Alignment.topRight,
          child: Banner(
            message: widget.environment,
            location: BannerLocation.topEnd,
            color: widget.bannerColor,
          ),
        ),
      ],
    );
  }

  Future<void> _openTalker() async {
    setState(() => _talkerOpen = true);
    try {
      await widget.navigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          // talker_flutter still builds on the in-framework Material library.
          // ignore: deprecated_member_use, temporary bridge until talker_flutter migrates to material_ui.
          builder: (context) => MaterialUiCompatibilityBridge(
            child: TalkerScreen(talker: context.di<Talker>()),
          ),
          settings: const RouteSettings(name: 'TalkerScreen'),
        ),
      );
    } finally {
      if (mounted) setState(() => _talkerOpen = false);
    }
  }
}
