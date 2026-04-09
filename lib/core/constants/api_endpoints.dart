/// Google Books API endpoint builder.
///
/// All API URL construction is centralized here so changes to the
/// base URL or query format only need to happen in one place.
class ApiEndpoints {
  ApiEndpoints._();

  static const String _baseUrl = 'https://www.googleapis.com/books/v1';

  /// Search for books by query string.
  /// [query] is auto-encoded for URL safety.
  /// [maxResults] defaults to 20 (Google's max is 40).
  static String searchVolumes(String query, {int maxResults = 20}) {
    final encoded = Uri.encodeComponent(query);
    return '$_baseUrl/volumes?q=$encoded&maxResults=$maxResults';
  }

  /// Search with language restriction (e.g., 'ml' for Malayalam).
  static String searchVolumesByLanguage(
    String query, {
    String langRestrict = 'en',
    int maxResults = 20,
  }) {
    final encoded = Uri.encodeComponent(query);
    return '$_baseUrl/volumes?q=$encoded&maxResults=$maxResults&langRestrict=$langRestrict';
  }

  /// Get a single book by its Google Books volume ID.
  static String volumeById(String id) => '$_baseUrl/volumes/$id';

  /// Alias for discovery query (usually returns general fiction/trending).
  static String discoverBooks(String query) => searchVolumes(query);
}
