import 'package:flutter/widgets.dart';

/// Who is looking at the app: the signed-in user's id, or null for a guest.
/// The app provides it above its navigators, so every page, also one opened
/// before the person signed in or out, follows the change (BRQ-01 S2, AC4).
class CurrentViewerScope extends InheritedWidget {
  const CurrentViewerScope({
    required this.userId,
    required super.child,
    super.key,
  });

  final String? userId;

  /// The viewer's id, rebuilding [context] when it changes. Null for a guest
  /// and without a scope.
  static String? watchUserId(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CurrentViewerScope>()?.userId;

  @override
  bool updateShouldNotify(CurrentViewerScope oldWidget) =>
      userId != oldWidget.userId;
}
