import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/error/api_backend_error.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:alconnect/features/auth/domain/onboarding_roles.dart';
import 'package:dio/dio.dart';

class OnboardingService implements IOnboardingService {
  OnboardingService({required this.apiService});

  final ApiService apiService;

  @override
  Future<List<Map<String, dynamic>>> fetchRoles() async {
    try {
      final response = await apiService.get(
        ApiConstants.urlOnboardingRoles,
        cacheTtl: ApiCacheTtls.reference,
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        final roles = data['roles'];
        if (roles is List) {
          final parsed = roles
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          return OnboardingRoles.filterAndOrder(parsed);
        }
      }
      return const [];
    } on DioException catch (e) {
      final backend = ApiBackendError.tryParse(e);
      throw Exception(backend?.message ?? 'Could not load roles');
    }
  }
}
