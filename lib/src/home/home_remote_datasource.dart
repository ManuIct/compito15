/// Contract for the source that fetches the Home API response.
///
/// Provide the application-specific implementation through
/// [homeRemoteDataSourceProvider]. The API endpoint and item schema are not
/// defined in this project, so this layer intentionally has no hard-coded URL.
abstract class HomeRemoteDataSource {
  Future<List<String>> fetchHome();
}

/// Default source used until the project is configured with a real API.
class OfflineHomeRemoteDataSource implements HomeRemoteDataSource {
  @override
  Future<List<String>> fetchHome() =>
      Future.error(StateError('Nessuna sorgente API Home configurata.'));
}
