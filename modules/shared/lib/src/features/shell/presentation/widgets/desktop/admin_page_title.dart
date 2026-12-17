import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The title of the browser tab (BRQ-13 R17): the screen the staff member
/// sees, then the name of the app. The app provides one; a title never holds
/// personal data.
class AdminDocumentTitle {
  /// The name of the app, in the interface language.
  String appName = '';

  /// What the screens on show call themselves; the innermost one wins.
  final Map<Object, ({int depth, String page})> _claims = {};
  Color? _color;

  /// What the tab says now.
  String get title {
    ({int depth, String page})? shown;
    for (final claim in _claims.values) {
      if (shown == null || claim.depth >= shown.depth) shown = claim;
    }
    return shown == null ? appName : '${shown.page} · $appName';
  }

  void claim(
    Object owner, {
    required int depth,
    required String page,
    required Color color,
  }) {
    _color = color;
    _claims[owner] = (depth: depth, page: page);
    _apply();
  }

  void release(Object owner) {
    if (_claims.remove(owner) != null) _apply();
  }

  void _apply() => unawaited(
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: title,
        primaryColor: _color?.toARGB32(),
      ),
    ),
  );
}

/// Names the browser tab after its screen while that screen is the one shown:
/// a screen covered by another one, or kept in a section that is not open,
/// gives the name up and takes it again when it is shown. Of two titles on
/// one screen the inner one wins, so a page header refines its section.
class AdminPageTitle extends StatefulWidget {
  const AdminPageTitle({required this.child, this.title, super.key});

  /// What the screen is, for example "Case KZ-2026-000008". Null claims
  /// nothing. No name of a person, phone number or e-mail.
  final String? title;
  final Widget child;

  @override
  State<AdminPageTitle> createState() => _AdminPageTitleState();
}

class _AdminPageTitleState extends State<AdminPageTitle> {
  AdminDocumentTitle? _documentTitle;

  @override
  void dispose() {
    _documentTitle?.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final documentTitle = _documentTitle = context.read<AdminDocumentTitle?>();
    final shown =
        Visibility.of(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final page = widget.title;
    if (documentTitle == null) return widget.child;
    if (shown && page != null) {
      documentTitle.claim(
        this,
        depth: (context as Element).depth,
        page: page,
        color: context.dsColors.primary,
      );
    } else {
      documentTitle.release(this);
    }
    return widget.child;
  }
}
