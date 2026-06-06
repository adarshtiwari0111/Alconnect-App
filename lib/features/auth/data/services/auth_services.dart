import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:alconnect/core/error/api_backend_error.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dio/dio.dart';
import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
// import 'package:get/get_utils/src/extensions/dynamic_extensions.dart';

/// Authentication gateway for Firebase + backend auth exchange.
///
/// Responsible for sign-in flows, token persistence, profile updates,
/// and auth/session-related backend calls.
class AuthServices implements IAuthService {
  final ApiService apiService;
  final ITokenService tokenService;
  final INotificationService _notificationService;

  AuthServices({
    required this.apiService,
    required this.tokenService,
    required INotificationService notificationService,
  }) : _notificationService = notificationService;

  Future<void> _initializeNotifications() async {
    try {
      await _notificationService.initialize();
    } catch (error) {
      printError(
          info:
              "Notification initialization failed. User will not receive notifications. Error: $error");
      // Notification setup should never block auth success.
    }
  }

  String? _normalizeRole(String? role) {
    final normalized = role?.trim();
    if (normalized == null || normalized.isEmpty) return null;

    const roleAliases = {
      'alumni': 'ALUMNI',
      'alumnus': 'ALUMNI',
      'student': 'STUDENT',
      'admin': 'ADMIN',
      'faculty': 'FACULTY',
      'administrative': 'ADMINISTRATIVE',
      'recruiter': 'RECRUITER',
    };

    return roleAliases[normalized.toLowerCase()] ??
        normalized.toUpperCase();
  }

  String _sanitizeAuthErrorMessage(String message) {
    final trimmed = message.trim();
    if (trimmed.contains('Invalid `') && trimmed.contains('invocation')) {
      return 'Server configuration error. Please try again later.';
    }
    if (trimmed.contains('Invalid scalar field') &&
        trimmed.contains('include statement')) {
      return 'Server database schema is out of date. Please try again later.';
    }
    const maxLen = 180;
    if (trimmed.length > maxLen) {
      return '${trimmed.substring(0, maxLen)}…';
    }
    return trimmed;
  }

  String _extractErrorMessage(Object error) {
    if (error is DioException) {
      final backend = ApiBackendError.tryParse(error);
      if (backend != null) {
        if (backend.code == 'DATABASE_SCHEMA_MISMATCH') {
          return 'Server is being updated. Please try again in a few minutes.';
        }
        return _sanitizeAuthErrorMessage(backend.message);
      }

      final data = error.response?.data;

      if (data is Map<String, dynamic>) {
        final code = data['code'];
        if (code == 'DATABASE_SCHEMA_MISMATCH') {
          return 'Server is being updated. Please try again in a few minutes.';
        }

        final message = data['message'];
        if (message is String && message.trim().isNotEmpty) {
          return _sanitizeAuthErrorMessage(message);
        }

        final errors = data['errors'];
        if (errors is List && errors.isNotEmpty) {
          final firstError = errors.first;
          if (firstError is Map<String, dynamic>) {
            final fieldMessage = firstError['message'];
            if (fieldMessage is String && fieldMessage.trim().isNotEmpty) {
              return fieldMessage;
            }
          }
        }
      }

      if (error.response?.statusCode == 500) {
        return "Server error during authentication. Please try again in a moment.";
      }
    }

    return "Authentication failed";
  }

  /// 🔐 Google Login / Signup (Unified)
  @override
  Future<Map<String, dynamic>> signInWithGoogle() async {
    final googleSignIn = GoogleSignIn();
    final firebaseAuth = FirebaseAuth.instance;
    GoogleSignInAccount? googleUser;
    try {
      googleUser = await googleSignIn.signIn();
      // 1️⃣ Trigger Google login
    } catch (e) {
      printError(info: "Error during Google Sign-In: $e");
      rethrow;
    }
    printInfo(
        info:
            "Google Sign-In user: ${googleUser?.email} ---------------------------------------------------");
    if (googleUser == null) {
      throw Exception("Google sign-in cancelled");
    }

    // 2️⃣ Get Google auth
    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // 3️⃣ Firebase authentication
    final userCredential = await firebaseAuth.signInWithCredential(credential);

    if (userCredential.user == null) {
      throw Exception("Firebase authentication failed");
    }

    // 4️⃣ Get Firebase ID token
    final idToken = await userCredential.user!.getIdToken(true);
    debugPrint("Firebase Auth URL: ${ApiConstants.firebaseAuth}");
    // 5️⃣ Send to backend
    late final Response<Map<String, dynamic>> response;
    try {
      response = await apiService.post(
        ApiConstants.firebaseAuth,
        {"idToken": idToken},
      );
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }

    final data = response.data?['data'];

    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];

    if (accessToken == null || refreshToken == null) {
      throw Exception("Invalid authentication response");
    }

    // 6️⃣ Save tokens securely
    await tokenService.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    await _initializeNotifications();

    return data; // contains user + provider
  }

  /// Returns backend auth payload: `{ user, accessToken, refreshToken, provider }`.
  @override
  Future<Map<String, dynamic>> firebaseLoginSignUp() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      throw Exception("No Firebase user found");
    }

    final idToken = await firebaseUser.getIdToken(true);

    late final Response<Map<String, dynamic>> response;
    try {
      response = await apiService.post(
        ApiConstants.firebaseAuth,
        {"idToken": idToken},
      );
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }

    final raw = response.data?['data'];
    if (raw is! Map) {
      throw Exception("Authentication failed");
    }
    final data = Map<String, dynamic>.from(raw);

    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];

    if (accessToken == null || refreshToken == null) {
      throw Exception("Authentication failed");
    }

    await tokenService.saveTokens(
      accessToken: accessToken.toString(),
      refreshToken: refreshToken.toString(),
    );

    await _initializeNotifications();

    return data;
  }

  /// 👤 Get Current User Profile
  @override
  Future<Response<Map<String, dynamic>>> getUserDetails() async {
    final response = await apiService.get(
      ApiConstants.urlGetUser,
      cacheTtl: ApiCacheTtls.profile,
    );
    return response;
  }

  /// ✏️ Update Profile (No userId required — backend extracts from JWT)
  @override
  Future<Response<Map<String, dynamic>>> updateProfile({
    required String name,
    String? photoURL,
    String? department,
    String? batch,
    String? degree,
    String? instituteId,
    String? mobile,
    String? designation,
    String? company,
    String? city,
    String? state,
    String? country,
    String? headline,
    List<String>? skills,
    String? linkedin,
    List<ProfileExperience>? experiences,
    List<ProfileEducation>? educations,
    String? role,
    String? verificationDocumentUrl,
    String? verificationDocumentType,
    String? collegeEmail,
  }) async {
    final payload = <String, dynamic>{
      "name": name,
      "photoURL": photoURL,
      "department": department,
      "batch": batch,
      "degree": degree,
      "instituteId": instituteId,
      "mobile": mobile,
      "designation": designation,
      "company": company,
      "city": city,
      "state": state,
      "country": country,
      "headline": headline,
      "skills": skills,
      "linkedin": linkedin,
      "experiences": experiences == null
          ? null
          : ProfileExperience.listToJson(experiences),
      "educations": educations == null
          ? null
          : ProfileEducation.listToJson(educations),
      "role": _normalizeRole(role),
    };

    if (verificationDocumentUrl != null &&
        verificationDocumentUrl.trim().isNotEmpty) {
      payload['verificationDocumentUrl'] = verificationDocumentUrl.trim();
    }
    if (verificationDocumentType != null &&
        verificationDocumentType.trim().isNotEmpty) {
      payload['verificationDocumentType'] = verificationDocumentType.trim();
    }
    if (collegeEmail != null && collegeEmail.trim().isNotEmpty) {
      payload['collegeEmail'] = collegeEmail.trim();
    }

    payload.removeWhere((key, value) {
      if (value == null) return true;
      if (value is String) {
        final trimmed = value.trim();
        if (key == 'linkedin') {
          return false;
        }
        if (trimmed.isEmpty) return true;
        if (key == 'photoURL' && trimmed.toLowerCase() == 'nill') {
          return false;
        }
        return trimmed.toLowerCase() == 'nill';
      }
      if (value is List) {
        if (key == 'experiences' || key == 'educations') {
          return false;
        }
        return value.isEmpty;
      }
      return false;
    });

    final response = await apiService.put(
      ApiConstants.urlUpdateProfile,
      payload,
    );

    return response;
  }

  Future<Response<Map<String, dynamic>>> updateCoverImage({
    required String coverImageUrl,
  }) async {
    return apiService.patch(
      ApiConstants.urlUpdateCover,
      {'coverImageUrl': coverImageUrl},
    );
  }

  @override
  Future<Response<Map<String, dynamic>>> sendPhoneOtp({
    required String mobile,
  }) async {
    return apiService.post(
      ApiConstants.urlPhoneSendOtp,
      {'mobile': mobile.trim()},
    );
  }

  @override
  Future<Response<Map<String, dynamic>>> verifyPhoneOtp({
    required String mobile,
    required String otp,
  }) async {
    return apiService.post(
      ApiConstants.urlPhoneVerifyOtp,
      {'mobile': mobile.trim(), 'otp': otp.trim()},
    );
  }

  /// 🚪 Logout (backend + local cleanup)
  @override
  Future<void> logout() async {
    try {
      final refreshToken = await tokenService.getRefreshToken();
      await apiService
          .post(ApiConstants.logout, {"refreshToken": refreshToken});
    } catch (_) {
      // even if backend fails, clear local tokens
    }

    await tokenService.clearTokens();
    await FirebaseAuth.instance.signOut();
  }

  /// ✅ Check Login Status
  @override
  Future<bool> isLoggedIn() async {
    return await tokenService.isLoggedIn();
  }

  /// Sends a Firebase password reset email for the given address.
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Enter your email address');
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: trimmed);
    } on FirebaseAuthException catch (e) {
      // Avoid revealing whether the account exists.
      if (e.code == 'user-not-found') return;
      rethrow;
    }
  }
}
