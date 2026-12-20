import 'package:core/data/missing_remote_data_source_error.dart';
import 'package:get_it/get_it.dart';

/// Fails at once when one of [remoteDataSources] has no implementation in
/// [container].
///
/// The template ships no implementation of its data sources: every module
/// lists the interfaces it needs (`<module>RemoteDataSources`), the app gathers
/// the lists and registers its own implementation of each. Without this check
/// the first screen that reads a missing one would fail deep in dependency
/// injection.
void ensureRemoteDataSourcesRegistered(
  GetIt container, {
  required Iterable<Type> remoteDataSources,
}) {
  final missing = <Type>[
    for (final type in remoteDataSources)
      if (!container.isRegistered<Object>(type: type)) type,
  ];
  if (missing.isNotEmpty) throw MissingRemoteDataSourceError(missing);
}
