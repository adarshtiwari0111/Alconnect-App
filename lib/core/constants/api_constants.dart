// import '../../constants/url_api.dart';

class ApiConstants {
  /// Override at build time:
  /// `--dart-define=API_HOST=api.yourdomain.com --dart-define=API_SCHEME=https`
  ///
  /// Local emulator example:
  /// `--dart-define=API_HOST=10.0.2.2:4090 --dart-define=API_SCHEME=http`
  static const _defaultHost = "ec2-51-20-1-71.eu-north-1.compute.amazonaws.com";
  static const ip =
      String.fromEnvironment('API_HOST', defaultValue: _defaultHost);
  static const _scheme =
      String.fromEnvironment('API_SCHEME', defaultValue: 'http');
  static const baseUrl = "$_scheme://$ip/v1";

  /// Public app metadata (no auth) — min version, store links.
  static const urlAppConfig = '/app/config';

  // Auth endpoints
  static const firebaseAuth = "/auth/firebase";
  static const refreshToken = "/auth/refresh-token";
  static const logout = "/auth/logout";
  static const urlEmailSendOtp = "/auth/email/send-otp";
  static const urlEmailVerifyOtp = "/auth/email/verify-otp";
  static const urlOnboardingRoles = "/auth/roles";
  // static const urlGoogle = "$baseUrl/user/sign-up/google";
  // static const urlEmailSingUp = "$baseUrl/user/auth/email/signup";
  // static const urlEmailSignIn = "$baseUrl/user/sign-in/email";
  // User endpoints
  static const urlGetUser = "/user/me";
  static const urlUpdateProfile = "/user/update-profile";
  static const urlUpdateCover = "/user/cover";
  static const urlPhoneSendOtp = "/user/phone/send-otp";
  static const urlPhoneVerifyOtp = "/user/phone/verify-otp";

  // Post endpoints
  static const urlGetAllPosts = "/post/getallposts";
  static const urlAddPost = "/post/addpost";
  static String postDetails(int postId) => "/post/$postId";
  static String postReactions(int postId) => "/post/$postId/reactions";
  static String postReaction(int postId) => "/post/$postId/react";
  static String postComment(int postId) => "/post/$postId/comment";
  static String postComments(int postId) => "/post/$postId/comments";
  static String postCommentByCommentId(String commentId) =>
      "/post/comment/$commentId";
  
  // Connection endpoints
  static const urlSendRequest = "/connection/request/send";

  static const urlAcceptRequest = "/connection/request/accept";
  static const urlcancelRequest = "/connection/request/cancel";
  static const urlrejectRequest = "/connection/request/reject";
  static const urlDisconnect = "/connection/disconnect";
  static const urlBlock = "/connection/block";

  static const urlConntionSuggesion = "/connection/suggestions";
  static const urlGetRecivedRequests = "/connection/request/received";
  static const urlGetSentRequests = "/connection/sent/list";

  static const urlGetConnection = "/connection/accepted/list";
  static const urlGetConnProf = "/connection/profile";

  // Notification / FCM endpoints
  static const urlFcmToken = "/user/device-token";

  static const urlGetNoti = "/notification";
  static const urlMarkAsRead = "/notification/read-all";
  static const urlClearAllNoti = "/notification/clear-all";
    static const urlReadNoti = "/notification/read/:id";
    static const urlDeleteNoti = "/notification/:id";

    static String withId(String path, String id) {
      final normalizedId = id.trim();
      return path.replaceFirst(':id', normalizedId);
    }
  


  // Job endpoints
  static const urlCreateJob = "/job/create";
  static const urlGetAllJobs = "/job/getalljobs";
  static const urlGetJobByCompany = "/job/company";
  static String urlApplyToJob(String jobId) => "/job/$jobId/apply";
  static String urlUpdateJob(String jobId) => "/job/$jobId";
  static String urlGetJobById(String jobId) => "/job/$jobId";

  // Business endpoints
  static const urlBusinesses = "/businesses";
  static const urlMyBusinesses = "/businesses/my-businesses";
  static const urlCollaboratingBusinesses = "/businesses/collaborating";
  static String urlBusinessById(String businessId) => "/businesses/$businessId";
  static String urlBusinessCollaborationRequests(String businessId) =>
      "/businesses/$businessId/collaboration-requests";
  static String urlBusinessCollaborationRequest(
    String businessId,
    String requestId,
  ) =>
      "/businesses/$businessId/collaboration-requests/$requestId";
  static String urlBusinessInterest(String businessId) =>
      "/businesses/$businessId/interest";
  static String urlBusinessInterests(String businessId) =>
      "/businesses/$businessId/interests";
  static String urlMyBusinessInterests(String businessId) =>
      "/businesses/$businessId/interests/mine";
  static String urlBusinessInterestStartChat(
    String businessId,
    String participantUserId,
  ) =>
      "/businesses/$businessId/interests/$participantUserId/start-chat";
  static String urlBusinessView(String businessId) =>
      "/businesses/$businessId/view";

  // Event endpoints
  static const urlGetAllEvents = '/events';
  static const urlCreateEvent = '/events';
  static const urlGetMyEvents = '/events/me/my-events';
  static const urlGetEventCategories = '/event-categories';
  static const urlSuggestCategory = '/event-categories/suggest';
  static String urlGetEventById(String id) => '/events/$id';
  static String urlUpdateEvent(String id) => '/events/$id';
  static String urlRegisterEvent(String id) => '/events/$id/register';
  static String urlCancelEventReg(String id) => '/events/$id/register';
  static String urlSendTeamRequest(String id) => '/events/$id/team-request';

  // External APIs — override cloud name via `--dart-define=CLOUDINARY_CLOUD_NAME=...`
  static const keyForcloudinary = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'ddxyppl3n',
  );
  static const urlUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'social',
  );
  static const urlGetCountries =
      'https://countriesnow.space/api/v0.1/countries/positions';
  static const urlUploadImages =
      'https://api.cloudinary.com/v1_1/$keyForcloudinary/image/upload';
  static const urlUploadVideos =
      'https://api.cloudinary.com/v1_1/$keyForcloudinary/video/upload';
  static const urlUploadAuto =
      'https://api.cloudinary.com/v1_1/$keyForcloudinary/auto/upload';
}
