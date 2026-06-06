import 'dart:io';

/// Checks real internet reachability (not just WiFi/mobile being on).
/// Uses a DNS lookup on a reliable host — no package needed for the check.
class ConnectivityHelper {
  ConnectivityHelper._();

  /// Returns true only if a real internet connection exists.
  /// Times out in 5 seconds to avoid blocking app start.
  static Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
