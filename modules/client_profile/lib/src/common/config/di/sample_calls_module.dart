import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The switches of every sample data source of this module, so one object
/// delays, holds, counts or fails their operations.
@module
abstract class SampleCallsModule {
  @singleton
  SampleCalls get sampleCalls => SampleCalls();
}
