import 'package:core/data/sample_data_in_production_error.dart';
import 'package:core/data/sample_data_source.dart';
import 'package:get_it/get_it.dart';

/// Fails at once when a production build has a [SampleDataSource] registered
/// and the configuration does not allow it.
///
/// A [SampleDataSource] is found through [remoteDataSources]: every module
/// lists the interfaces of its data sources (`<Module>DataSources`), and the
/// guard asks the container for each. An interface the container does not
/// know is skipped.
void ensureNoSampleDataInProduction(
  GetIt container, {
  required Iterable<Type> remoteDataSources,
  required bool isProduction,
  required bool allowSampleData,
}) {
  if (!isProduction || allowSampleData) return;
  final samples = <String>[
    for (final type in remoteDataSources)
      if (container.isRegistered<Object>(type: type) &&
          container<Object>(type: type) is SampleDataSource)
        container<Object>(type: type).runtimeType.toString(),
  ];
  if (samples.isNotEmpty) throw SampleDataInProductionError(samples);
}
