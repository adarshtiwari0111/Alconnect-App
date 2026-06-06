import 'dart:io';

import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateRequirement {
  const AppUpdateRequirement({
    required this.forceUpdate,
    required this.storeUrl,
    required this.currentBuild,
    required this.minBuild,
  });

  final bool forceUpdate;
  final String storeUrl;
  final int currentBuild;
  final int minBuild;

  bool get updateRequired => currentBuild < minBuild;
}

/// Checks `/app/config` for minimum supported build numbers.
class AppUpdateService {
  AppUpdateService({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<AppUpdateRequirement?> checkForRequiredUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 1;

      final response = await _apiService.get(
        ApiConstants.urlAppConfig,
        cacheTtl: ApiCacheTtls.none,
        forceRefresh: true,
      );

      final body = response.data;
      if (body == null) return null;

      final data = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;

      final minBuild = _readMinBuild(data);
      if (minBuild <= 0) return null;

      final storeUrl = _readStoreUrl(data);
      final forceUpdate = data['forceUpdate'] == true;

      return AppUpdateRequirement(
        forceUpdate: forceUpdate,
        storeUrl: storeUrl,
        currentBuild: currentBuild,
        minBuild: minBuild,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[AppUpdateService] check failed: $e');
      return null;
    }
  }

  int _readMinBuild(Map<String, dynamic> data) {
    if (Platform.isIOS) {
      return _asInt(data['minIosBuildNumber']);
    }
    return _asInt(data['minAndroidVersionCode']);
  }

  String _readStoreUrl(Map<String, dynamic> data) {
    if (Platform.isIOS) {
      return data['appStoreUrl']?.toString() ?? '';
    }
    return data['playStoreUrl']?.toString() ?? '';
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> openStore(String storeUrl) async {
    if (storeUrl.trim().isEmpty) return;
    final uri = Uri.tryParse(storeUrl.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
