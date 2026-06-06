import 'package:get/get.dart';

import 'app_pages.dart';
import 'app_routes.dart';

/// Thin routing facade consumed by `App`.
///
/// Keeping this indirection makes it easier to evolve routing strategy
/// without touching app shell setup.
class AppRouter {
  static String get initialRoute => AppRoutes.splash;

  static List<GetPage<dynamic>> get pages => AppPages.pages;
}
