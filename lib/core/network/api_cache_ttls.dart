/// Shared GET cache TTLs for [ApiService.get].
///
/// Use [none] for search/filter queries and real-time payloads.
class ApiCacheTtls {
  ApiCacheTtls._();

  static const Duration none = Duration.zero;

  /// Rarely-changing reference data (categories, onboarding roles).
  static const Duration reference = Duration(hours: 1);

  /// Paginated feeds and explore lists (default tab, no active search).
  static const Duration feed = Duration(seconds: 60);

  /// Current-user owned lists (my events, my businesses).
  static const Duration userOwned = Duration(seconds: 45);

  /// Entity detail pages.
  static const Duration detail = Duration(seconds: 90);

  /// Connections, suggestions, profile network.
  static const Duration social = Duration(seconds: 45);

  /// Notifications and connection request inboxes.
  static const Duration inbox = Duration(seconds: 30);

  /// Chat inbox / unread counts (short-lived).
  static const Duration realtime = Duration(seconds: 15);

  /// Current user profile snapshot.
  static const Duration profile = Duration(seconds: 30);
}
