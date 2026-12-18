/// Thrown when a production build starts with sample data registered.
class SampleDataInProductionError extends StateError {
  SampleDataInProductionError(Iterable<String> samples)
    : super(
        'This production build still uses sample data: '
        '${samples.join(', ')}. Register your own implementation of each '
        'data source (see the README, "Connect your backend"), or set '
        'ALLOW_SAMPLE_DATA to true in the build configuration to run the '
        'samples on purpose.',
      );
}
