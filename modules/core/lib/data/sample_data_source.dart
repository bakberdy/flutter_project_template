/// Marks a data source that answers from memory instead of a server.
///
/// The template registers one for every remote data source, so the app runs
/// without a backend. An app replaces each with its own implementation. The
/// app refuses to start a production build while a marked one is registered.
abstract interface class SampleDataSource {}
