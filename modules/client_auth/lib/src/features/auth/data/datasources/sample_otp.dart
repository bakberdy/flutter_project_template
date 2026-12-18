import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:client_auth/src/features/auth/data/models/sms_code_challenge.dart';
import 'package:clock/clock.dart';

/// The rules of the SMS codes of the sample data: a code has six digits and
/// lives five minutes, a new one may be asked for after 60 seconds, a number
/// gets [numberLimitPerHour] codes an hour and a device
/// [deviceLimitPerHour]; the right code is [validCode], a wrong one costs one
/// of [attemptsPerCode] attempts.
class SampleOtp {
  const SampleOtp._();

  static const validCode = '123456';
  static const numberLimitPerHour = 5;
  static const deviceLimitPerHour = 10;
  static const attemptsPerCode = 3;
  static const lifetime = Duration(minutes: 5);
  static const resendAfter = Duration(seconds: 60);

  static final RegExp _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  static bool isValidPhone(String phone) => _e164.hasMatch(phone);
}

/// One code that was sent.
class SentCode {
  SentCode({required this.phone, required this.expiresAt});

  final String phone;
  final DateTime expiresAt;
  int attemptsLeft = SampleOtp.attemptsPerCode;
}

/// Sends and checks codes for one data source.
class SampleOtpDesk {
  SampleOtpDesk({required this.idPrefix});

  final String idPrefix;
  final Map<String, SentCode> _codes = {};
  final Map<String, SentCode> _latest = {};
  final Map<String, List<DateTime>> _sentByPhone = {};
  final List<DateTime> _sentByDevice = [];

  /// The numbers a code was sent to, oldest first.
  final List<String> requestedPhones = [];

  /// Sends a code to [phone], or throws the error of the rule it breaks.
  SmsCodeChallenge request(String phone, {required String path}) {
    if (!SampleOtp.isValidPhone(phone)) {
      throw sampleApiError(
        path: path,
        statusCode: 422,
        errorCode: 'INVALID_PHONE_NUMBER',
      );
    }
    if (phone == SampleAccounts.undeliverablePhone) {
      throw sampleApiError(
        path: path,
        statusCode: 503,
        errorCode: 'OTP_DELIVERY_FAILED',
      );
    }
    final now = clock.now();
    final hourAgo = now.subtract(const Duration(hours: 1));
    final sent = (_sentByPhone[phone] ??= [])
      ..removeWhere((at) => at.isBefore(hourAgo));
    _sentByDevice.removeWhere((at) => at.isBefore(hourAgo));
    // A code that cannot be used any more may be replaced at once; a usable
    // one only after the resend delay.
    if (sent.isNotEmpty &&
        (_latest[phone]?.attemptsLeft ?? 1) > 0 &&
        now.isBefore(sent.last.add(SampleOtp.resendAfter))) {
      throw sampleApiError(
        path: path,
        statusCode: 429,
        errorCode: 'OTP_RESEND_TOO_EARLY',
        retryAt: sent.last.add(SampleOtp.resendAfter),
      );
    }
    if (sent.length >= SampleOtp.numberLimitPerHour) {
      throw sampleApiError(
        path: path,
        statusCode: 429,
        errorCode: 'OTP_NUMBER_LIMIT_REACHED',
        retryAt: sent.first.add(const Duration(hours: 1)),
      );
    }
    if (_sentByDevice.length >= SampleOtp.deviceLimitPerHour) {
      throw sampleApiError(
        path: path,
        statusCode: 429,
        errorCode: 'OTP_DEVICE_LIMIT_REACHED',
        retryAt: _sentByDevice.first.add(const Duration(hours: 1)),
      );
    }
    sent.add(now);
    _sentByDevice.add(now);
    requestedPhones.add(phone);
    final id = '$idPrefix-${requestedPhones.length}';
    // The code of an `expiredPhone` is born expired.
    final expiresAt = phone == SampleAccounts.expiredPhone
        ? now.subtract(const Duration(seconds: 1))
        : now.add(SampleOtp.lifetime);
    _latest[phone] = _codes[id] = SentCode(phone: phone, expiresAt: expiresAt);
    return SmsCodeChallenge(
      otpRequestId: id,
      codeLength: SampleOtp.validCode.length,
      expiresAt: expiresAt,
      resendAvailableAt: now.add(SampleOtp.resendAfter),
    );
  }

  /// The number whose code [otpRequestId] was, once [code] is right and
  /// fresh; throws the error of the rule it breaks. A code is used once.
  String check({
    required String otpRequestId,
    required String code,
    required String path,
  }) {
    final sent = _codes[otpRequestId];
    if (sent == null) {
      throw sampleApiError(
        path: path,
        statusCode: 404,
        errorCode: 'OTP_REQUEST_NOT_FOUND',
      );
    }
    if (sent.attemptsLeft <= 0) {
      throw sampleApiError(
        path: path,
        statusCode: 422,
        errorCode: 'OTP_CODE_INVALIDATED',
      );
    }
    if (!clock.now().isBefore(sent.expiresAt)) {
      throw sampleApiError(
        path: path,
        statusCode: 422,
        errorCode: 'OTP_CODE_EXPIRED',
      );
    }
    if (code != SampleOtp.validCode) {
      sent.attemptsLeft -= 1;
      throw sampleApiError(
        path: path,
        statusCode: 422,
        errorCode: sent.attemptsLeft <= 0
            ? 'OTP_CODE_INVALIDATED'
            : 'OTP_CODE_INVALID',
        attemptsLeft: sent.attemptsLeft,
      );
    }
    sent.attemptsLeft = 0;
    return sent.phone;
  }
}
