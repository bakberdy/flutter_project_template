import 'package:client_auth/src/common/data/models/account_restriction_model/account_restriction_model.dart';
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/legal_document_text_model/legal_document_text_model.dart';
import 'package:client_auth/src/common/data/models/phone_verification_result_model/phone_verification_result_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_result_model/sign_in_result_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';
import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// Each model reads snake case keys and writes back what it read.
void main() {
  test('app config: the gate kind and the maintenance window', () {
    final json = {
      'version_gate': {
        'kind': 'required',
        'latest_version': '2.0.0',
        'store_url': null,
      },
      'maintenance': {
        'starts_at': '2026-03-01T10:00:00.000Z',
        'ends_at': '2026-03-01T12:00:00.000Z',
      },
    };

    final config = AppConfigModel.fromJson(json);

    expect(config.versionGate?.kind, AppUpdateKind.mandatory);
    expect(config.maintenance?.endsAt, DateTime.utc(2026, 3, 1, 12));
    expect(config.toJson(), json);
  });

  test('an unknown gate kind cannot be read', () {
    expect(
      () => AppConfigModel.fromJson(const {
        'version_gate': {'kind': 'sometimes', 'latest_version': '2.0.0'},
      }),
      throwsFormatException,
    );
  });

  test('a sign-in carries the tokens and the restriction', () {
    final json = {
      'user_id': 'user-1',
      'tokens': {'access_token': 'a', 'refresh_token': 'r'},
      'consent_required': false,
      'restriction': {
        'status': 'banned',
        'reason': 'Spam',
        'blocked_until': null,
      },
    };

    final result = SignedInResultModel.fromJson(json);

    expect(result.restriction?.status, UserStatus.banned);
    expect(result.toJson(), json);
    expect(
      () => AccountRestrictionModel.fromJson(const {'status': 'active'}),
      throwsFormatException,
    );
  });

  test('a registration requirement and a phone link', () {
    final registration = {
      'registration_token': 't',
      'expires_at': '2026-03-01T10:00:00.000Z',
    };
    final link = {
      'link_token': 'l',
      'link_expires_at': '2026-03-01T10:00:00.000Z',
      'existing_account': {
        'user_id': 'user-2',
        'display_name': 'Aida',
        'avatar_url': null,
        'is_deleted': false,
      },
    };

    expect(
      RegistrationRequiredResultModel.fromJson(registration).toJson(),
      registration,
    );
    expect(PhoneLinkRequiredResultModel.fromJson(link).toJson(), link);
  });

  test('an SMS code request, a document text and a device', () {
    final code = {
      'otp_request_id': 'otp-1',
      'code_length': 6,
      'expires_at': '2026-03-01T10:05:00.000Z',
      'resend_available_at': '2026-03-01T10:01:00.000Z',
    };
    const text = {'title': 'Terms', 'summary': 'Short', 'body': 'Long'};
    const device = {'platform': 'ios', 'label': 'iPhone'};

    expect(
      SmsCodeRequestModel.fromJson(code).props,
      SmsCodeRequest(
        otpRequestId: 'otp-1',
        codeLength: 6,
        expiresAt: DateTime.utc(2026, 3, 1, 10, 5),
        resendAvailableAt: DateTime.utc(2026, 3, 1, 10, 1),
      ).props,
    );
    expect(SmsCodeRequestModel.fromJson(code).toJson(), code);
    expect(
      LegalDocumentTextModel.fromJson(text).props,
      const LegalDocumentText(
        title: 'Terms',
        summary: 'Short',
        body: 'Long',
      ).props,
    );
    expect(DeviceDescriptionModel.fromJson(device).toJson(), device);
  });
}
