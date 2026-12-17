import 'package:shared/src/features/admin/domain/contracts/admin_section.dart';

/// What the staff member is asked about before unsaved input is left.
enum AdminLeaveKind {
  /// Going on loses the input (Back, closing a form, its own section).
  discard,

  /// Another section is opened; the input stays in its own one, unsaved.
  switchSection,
}

/// An open form with input, as the shell asks about it.
abstract interface class AdminUnsavedForm {
  /// Whether the form holds input that was not saved.
  bool get isDirty;

  /// Whether the form is on screen.
  bool get isVisible;

  /// The address of the screen the form is on; null for a dialog.
  String? get location;
}

/// The forms of the Web Admin that may hold unsaved input, and the question
/// asked before it is left (BRQ-13 R16). The app provides one and gives it
/// the dialog; the forms register themselves through `AdminUnsavedGuard`.
class AdminUnsavedChanges {
  AdminUnsavedChanges({required this._ask});

  /// Shows the question and completes with true to go on.
  final Future<bool> Function(AdminLeaveKind kind) _ask;
  final Set<AdminUnsavedForm> _forms = {};
  bool _asking = false;

  void register(AdminUnsavedForm form) => _forms.add(form);

  void unregister(AdminUnsavedForm form) => _forms.remove(form);

  /// The forms that hold unsaved input now.
  Iterable<AdminUnsavedForm> get dirtyForms =>
      _forms.where((form) => form.isDirty);

  bool get hasUnsaved => dirtyForms.isNotEmpty;

  /// Whether the form on screen holds unsaved input.
  bool get hasVisibleUnsaved => dirtyForms.any((form) => form.isVisible);

  /// Whether a screen of [section] holds unsaved input, shown or not.
  bool hasUnsavedIn(AdminSection section) =>
      dirtyForms.any((form) => sectionOf(form.location) == section);

  /// Asks, and completes with whether to go on. While a question is open
  /// nothing else goes on.
  Future<bool> confirm(AdminLeaveKind kind) async {
    if (_asking) return false;
    _asking = true;
    try {
      return await _ask(kind);
    } finally {
      _asking = false;
    }
  }

  /// The section of an address of the shell (`/home/<section>/…`).
  static AdminSection? sectionOf(String? location) {
    if (location == null) return null;
    final segments = Uri.parse(location).pathSegments;
    return segments.length < 2 ? null : AdminSection.fromSegment(segments[1]);
  }
}
