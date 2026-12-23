import 'package:core/monitoring/crashlytics/crashlytics_provider.dart';
import 'package:talker/talker.dart';

class TalkerCrashProvider implements CrashlyticsProvider {
  const TalkerCrashProvider(this._talker);

  final Talker _talker;

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    Map<String, dynamic>? data,
  }) async {
    final parts = <String>[];

    if (reason != null) {
      parts.add('Reason: $reason');
    }

    if (data != null && data.isNotEmpty) {
      parts.add('Data: $data');
    }

    final message = parts.isEmpty
        ? 'Crash recorded: $exception'
        : 'Crash recorded: $exception (${parts.join(', ')})';

    _talker.logCustom(
      TalkerLog(
        message,
        // Talker log title, developer log metadata. hardcoded-ui-text: allow
        title: 'Crash',
        logLevel: LogLevel.error,
        exception: exception,
        stackTrace: stackTrace,
      ),
    );
  }

  @override
  Future<void> log(String message) async {
    _talker.logCustom(
      // Talker log title, developer log metadata. hardcoded-ui-text: allow
      TalkerLog(message, title: 'Crash', logLevel: LogLevel.info),
    );
  }
}
