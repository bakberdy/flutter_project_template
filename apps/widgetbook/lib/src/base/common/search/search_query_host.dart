import 'package:material_ui/material_ui.dart';

/// Owns the text controller of a search use case, so the query survives
/// knob changes and starts as [initialQuery] (Figma `Value=Filled`).
class SearchQueryHost extends StatefulWidget {
  const SearchQueryHost({
    required this.initialQuery,
    required this.builder,
    super.key,
  });

  final String initialQuery;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<SearchQueryHost> createState() => _SearchQueryHostState();
}

class _SearchQueryHostState extends State<SearchQueryHost> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );

  @override
  void didUpdateWidget(SearchQueryHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another use case or knob value: start from its query.
    if (oldWidget.initialQuery != widget.initialQuery) {
      _controller.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
