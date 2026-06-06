import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/error/api_backend_error.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:dio/dio.dart';

class EmailVerificationService implements IEmailVerificationService {
  EmailVerificationService({required this.apiService});

  final ApiService apiService;

  String _messageFromError(Object error) {
    if (error is DioException) {
      final backend = ApiBackendError.tryParse(error);
      if (backend != null && backend.message.isNotEmpty) {
        return backend.message;
      }
    }
    return 'Could not complete email verification';
  }

  @override
  Future<String?> sendOtp(String email, {required String role}) async {
    try {
      final apiRole = MnitEligibility.normalizeRole(role);
      final response = await apiService.post(
        ApiConstants.urlEmailSendOtp,
        {
          'email': email.trim(),
          'role': apiRole,
        },
      );
      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        final debugOtp = data['debugOtp'];
        if (debugOtp != null) return debugOtp.toString();
      }
      return null;
    } catch (e) {
      throw Exception(_messageFromError(e));
    }
  }

  @override
  Future<bool> verifyOtp(String email, String otp,
      {required String role}) async {
    try {
      final apiRole = MnitEligibility.normalizeRole(role);
      final response = await apiService.post(
        ApiConstants.urlEmailVerifyOtp,
        {
          'email': email.trim(),
          'otp': otp.trim(),
          'role': apiRole,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception(_messageFromError(e));
    }
  }
}
