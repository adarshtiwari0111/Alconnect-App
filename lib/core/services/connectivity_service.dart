import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Reactive connectivity service.
/// Exposes [isOnline] observable that updates automatically.
/// Also provides [hasRealInternet] for actual DNS reachability check.
class ConnectivityService extends GetxService {
  final isOnline = true.obs;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = Connectivity().onConnectivityChanged.listen((results) async {
      final connected = results.any((r) => r != ConnectivityResult.none);
      if (connected) {
        isOnline.value = await hasRealInternet();
      } else {
        isOnline.value = false;
      }
    });
    _checkNow();
  }

  Future<void> _checkNow() async {
    isOnline.value = await hasRealInternet();
  }

  static Future<bool> hasRealInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
