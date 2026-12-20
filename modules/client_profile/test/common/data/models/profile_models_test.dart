import 'package:client_profile/src/common/data/models/account_model/account_model.dart';
import 'package:client_profile/src/features/data_export/data/models/data_export_model/data_export_model.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_preview_model/deletion_preview_model.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_requested_model/deletion_requested_model.dart';
import 'package:client_profile/src/features/profile_editor/data/models/editable_profile_model/editable_profile_model.dart';
import 'package:client_profile/src/features/sessions/data/models/device_session_model/device_session_model.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// Each model reads snake case keys and writes back what it read.
void main() {
  test('account', () {
    final json = {
      'id': 'user-1',
      'email': '',
      'status': 'active',
      'is_verified': true,
      'created_at': '2026-01-01T00:00:00.000Z',
      'display_name': 'Aida',
    };

    final account = AccountModel.fromJson(json);

    expect(account.status, UserStatus.active);
    expect(account.restriction, isNull);
    expect(account.toJson(), json);
  });

  test('device session', () {
    final json = {
      'id': 's1',
      'platform': 'ios',
      'device_label': 'iPhone',
      'app_version': '1.4.0',
      'last_active_at': '2026-11-29T10:00:00.000Z',
      'is_current': true,
    };

    final session = DeviceSessionModel.fromJson(json);

    expect(session.platform, DevicePlatform.ios);
    expect(session.toJson(), json);
  });

  test('data export', () {
    final json = {
      'id': 'e1',
      'status': 'ready',
      'requested_at': '2026-11-01T00:00:00.000Z',
      'due_on': '2026-11-30T00:00:00.000Z',
      'next_request_available_at': '2026-12-01T00:00:00.000Z',
      'ready_at': '2026-11-02T00:00:00.000Z',
      'link_expires_at': null,
    };

    final export = DataExportModel.fromJson(json);

    expect(export.status, DataExportStatus.ready);
    expect(export.toJson(), json);
  });

  test('deletion preview, deletion request and editable profile', () {
    const preview = {'erasure_days': 14};
    const requested = {'due_on': '2026-12-21T00:00:00.000Z'};
    const editable = {'display_name': 'Aida'};

    expect(DeletionPreviewModel.fromJson(preview).toJson(), preview);
    expect(DeletionRequestedModel.fromJson(requested).toJson(), requested);
    expect(EditableProfileModel.fromJson(editable).toJson(), editable);
  });
}
