/// Centralized named route definitions for the whole app.
///
/// Keep every navigable screen path here so route usage stays consistent
/// across features and refactors.
abstract class AppRoutes {
  // Root
  static const splash = '/';
  static const navigation = '/navigation';

  // Auth
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  // static const signup = '/signup';
  static const signupAccount = '/signup/account';
  static const signupEmail = '/signup/email';
  static const signupOtp = '/signup/otp';
  static const verificationDocument = '/signup/verification-document';
  static const onboardingEducation = '/onboarding/education';
  static const onboardingProfessional = '/onboarding/professional';
  static const onboardingPhone = '/onboarding/phone';
  static const onboardingPhoto = '/onboarding/photo';
  static const profileCreation = '/profile-creation';

  // Profile
  static const profile = '/profile';
  static const connectionsList = '/connections/list';

  // Chat
  static const inbox = '/inbox';
  static const newMessage = '/new-message';
  static const chat = '/chat';

  // Business
  static const businessCreate = '/business/create';
  static const businessDetails = '/business/details';
  static const businessEdit = '/business/edit';
  static const collaborationRequests = '/business/collaboration-requests';
  static const businessInterests = '/business/interests';

  // Jobs
  static const jobFeed = '/jobs';
  static const jobDetails = '/jobs/details';
  static const jobPost = '/jobs/post';

  // Posts
  static const postDetails = '/posts/details';
  static const userPosts = '/user/posts';

  // Explore
  static const explore = '/explore';
  static const invitationManager = '/invitations';

  // Events
  static const discoverEvents = '/discover-events';
  static const eventDetails = '/events/details';
  static const eventCreate = '/events/create';
  static const eventEdit = '/events/edit';
  static const eventMyEvents = '/events/my-events';
}
