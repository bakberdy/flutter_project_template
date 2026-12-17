import 'package:flutter/widgets.dart';

/// Calls [onChanged] with the new language code each time the interface
/// language changes while [child] is mounted, also when it is off screen
/// (BRQ-14 S1, AC2). The language at mount is not reported.
///
/// The app stores the chosen language before it changes the locale, so a
/// request made from [onChanged] already asks the server for the new one.
/// Texts the server translates (catalogs, places, labels) are loaded again
/// here.
class InterfaceLanguageListener extends StatefulWidget {
  const InterfaceLanguageListener({
    required this.onChanged,
    required this.child,
    super.key,
  });

  final void Function(BuildContext context, String languageCode) onChanged;
  final Widget child;

  @override
  State<InterfaceLanguageListener> createState() =>
      _InterfaceLanguageListenerState();
}

class _InterfaceLanguageListenerState extends State<InterfaceLanguageListener> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final previous = _languageCode;
    final current = Localizations.localeOf(context).languageCode;
    if (current == previous) return;
    _languageCode = current;
    if (previous != null) widget.onChanged(context, current);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
