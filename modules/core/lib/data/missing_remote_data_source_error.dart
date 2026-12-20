/// Thrown when the app starts without an implementation of a data source.
class MissingRemoteDataSourceError extends StateError {
  MissingRemoteDataSourceError(Iterable<Type> missing)
    : super(
        'No implementation is registered for: ${missing.join(', ')}. '
        'Register your own implementation of each data source (see '
        'docs/connect-your-backend.md).',
      );
}
