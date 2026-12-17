import 'package:flutter/widgets.dart';
import 'package:shared/src/common/presentation/widgets/current_viewer_scope.dart';

/// Calls [onChanged] each time the viewer of the [CurrentViewerScope] changes
/// while [child] is mounted, also when it is off screen: what it loaded for
/// the previous viewer is loaded again. The viewer at mount is not reported.
class ViewerChangeListener extends StatefulWidget {
  const ViewerChangeListener({
    required this.onChanged,
    required this.child,
    super.key,
  });

  final void Function(BuildContext context) onChanged;
  final Widget child;

  @override
  State<ViewerChangeListener> createState() => _ViewerChangeListenerState();
}

class _ViewerChangeListenerState extends State<ViewerChangeListener> {
  String? _userId;
  bool _mountedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = CurrentViewerScope.watchUserId(context);
    final changed = _mountedOnce && userId != _userId;
    _userId = userId;
    _mountedOnce = true;
    if (changed) widget.onChanged(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
