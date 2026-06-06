/// Shared pagination defaults for list endpoints.
class ApiPagination {
  ApiPagination._();

  static const int initialPage = 1;

  /// First-page size for feeds; load more on scroll after this.
  static const int defaultPageSize = 10;
}
