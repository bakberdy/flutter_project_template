/// Marks a data source that answers from memory instead of a server.
///
/// The template registers one for every remote data source, so the app runs
/// without a backend. An app replaces each with its own implementation. A
/// production build refuses to start while a marked one is registered (see
/// `ensureNoSampleDataInProduction`), unless the build configuration sets
/// `ALLOW_SAMPLE_DATA`.
abstract interface class SampleDataSource {}
