import 'package:design_system/src/common/inputs/internal/ds_options_panel.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// The field side of an open list: holds the latest [DsOptionsSnapshot]
/// of the field. [sync] is called from the field's build; while a frame is
/// being built the change is passed on after it (the list lives in another
/// route and cannot be marked dirty during this build).
class DsOptionsSource<T extends Object>
    extends ValueNotifier<DsOptionsSnapshot<T>> {
  DsOptionsSource(super._value);

  bool _scheduled = false;
  DsOptionsSnapshot<T>? _pending;
  bool _disposed = false;

  void sync(DsOptionsSnapshot<T> snapshot) {
    if (snapshot == value) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase != SchedulerPhase.persistentCallbacks) {
      value = snapshot;
      return;
    }
    _pending = snapshot;
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final pending = _pending;
      _pending = null;
      if (!_disposed && pending != null) value = pending;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
