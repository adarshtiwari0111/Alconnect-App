import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import 'package:alconnect/models/user/profile_entry_models.dart';

abstract class ITokenService {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<String?> getUserId();
  Future<bool> isAccessTokenExpired();
  Future<bool> isLoggedIn();
  Future<void> clearTokens();
}

abstract class ITokenRefreshService {
  Future<Map<String, String>?> refreshToken();
}

abstract class IAuthService {
  Future<Map<String, dynamic>> signInWithGoogle();
  Future<Map<String, dynamic>> firebaseLoginSignUp();
  Future<dio.Response<Map<String, dynamic>>> getUserDetails();
  Future<dio.Response<Map<String, dynamic>>> updateProfile({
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
  });
  Future<dio.Response<Map<String, dynamic>>> sendPhoneOtp({
    required String mobile,
  });
  Future<dio.Response<Map<String, dynamic>>> verifyPhoneOtp({
    required String mobile,
    required String otp,
  });
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<void> sendPasswordResetEmail(String email);
}

abstract class IEmailVerificationService {
  Future<String?> sendOtp(String email, {required String role});
  Future<bool> verifyOtp(String email, String otp, {required String role});
}

abstract class IOnboardingService {
  Future<List<Map<String, dynamic>>> fetchRoles();
}

abstract class IPostService {
  Future<dio.Response<dynamic>> getPosts(int page, int limit, String? userID,
      {String? search, dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> getPostDetails(
      {required int postId, dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> getPostReactions(
      {required int postId, dio.CancelToken? cancelToken});

  Future<dio.Response<dynamic>> addPost({
    required String userId,
    required String description,
    required String headline,
    List<String>? postImages,
    List<String>? tags,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> addOrDeleteReaction({
    required int postId,
    required String reactionType,
    bool remove,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> addComment({
    required int postId,
    required String comment,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> getPostComments({
    required int postId,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> updateComment({
    required String commentId,
    required String comment,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> deleteComment({
    required String commentId,
    dio.CancelToken? cancelToken,
  });
}

abstract class IBusinessService {
  Future<dio.Response?> getAllBusinesses(
    int page,
    int limit, {
    String? search,
    String? industry,
    String? domain,
    String? stage,
    String? ownership,
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response?> getBusinessById(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> recordBusinessView(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> createBusiness(Map<String, dynamic> businessData,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> updateBusiness(
      String businessId, Map<String, dynamic> businessData,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> deleteBusiness(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> requestCollaboration(String businessId, String message,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> getCollaborationRequests(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> updateCollaborationRequestStatus(
      String businessId, String requestId, String status,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> getMyBusinesses({dio.CancelToken? cancelToken});
  Future<dio.Response?> getCollaboratingBusinesses(
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> showInterest(
    String businessId,
    String interestType, {
    String message = '',
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response?> getBusinessInterests(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> getMyInterestsForBusiness(String businessId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response?> startChatFromBusinessInterest(
    String businessId,
    String participantUserId, {
    dio.CancelToken? cancelToken,
  });
}

abstract class IConnectionService {
  Future<dio.Response<dynamic>> getSuggestions({
    int page,
    int limit,
    String? search,
    dio.CancelToken? cancelToken,
  });

  Future<dio.Response<dynamic>> sendRequest(String userId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> getRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response<dynamic>> getSentRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response<dynamic>> updateRequestStatus(
      String requestId, String status,
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> getConnections({
    String? search,
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response<dynamic>> getProfileNetwork(String userId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> sendProfileRequest(String userId,
      {dio.CancelToken? cancelToken});
}

abstract class INotificationApiService {
  Future<dio.Response<dynamic>> getNotifications({
    int page,
    int limit,
    dio.CancelToken? cancelToken,
  });
  Future<dio.Response<dynamic>> markAllNotificationsAsRead(
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> markNotificationAsRead(String notificationId,
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> clearAllNotifications(
      {dio.CancelToken? cancelToken});
  Future<dio.Response<dynamic>> deleteNotification(String notificationId,
      {dio.CancelToken? cancelToken});
}

abstract class INotificationService {
  Future<void> initialize();
}

abstract class INotificationEventDelegate {
  Future<void> syncOnResume();
  void handleNotificationTap(Map<String, dynamic> data);
}
