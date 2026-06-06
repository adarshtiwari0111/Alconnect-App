import 'package:alconnect/features/navigation/presentation/navigation_menu.dart';
import 'package:get/get.dart';

import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_screen.dart';
import '../../features/auth/presentation/pages/profile_creation_screen.dart';
// import '../../features/auth/presentation/pages/signup_screen.dart';
import '../../features/auth/presentation/pages/onboarding/signup_account_screen.dart';
import '../../features/auth/presentation/pages/onboarding/signup_email_screen.dart';
import '../../features/auth/presentation/pages/onboarding/signup_otp_screen.dart';
import '../../features/auth/presentation/pages/onboarding/verification_document_screen.dart';
import '../../features/auth/presentation/pages/onboarding/onboarding_education_screen.dart';
import '../../features/auth/presentation/pages/onboarding/onboarding_professional_screen.dart';
import '../../features/auth/presentation/pages/onboarding/onboarding_phone_screen.dart';
import '../../features/auth/presentation/pages/onboarding/onboarding_photo_screen.dart';
import '../../features/business/presentation/pages/business_details_screen.dart';
import '../../features/business/presentation/pages/business_edit_screen.dart';
import '../../features/business/presentation/pages/business_interests_screen.dart';
import '../../features/business/presentation/pages/collaboration_requests_screen.dart';
import '../../features/business/presentation/pages/create_business_screen.dart';
import '../../features/chat/presentation/pages/chat_screen.dart';
import '../../features/chat/presentation/pages/inbox_screen.dart';
import '../../features/chat/presentation/pages/new_message_screen.dart';
import '../../features/auth/presentation/pages/splash_screen.dart';
// import '../../features/home/presentation/pages/home_page.dart';
import '../../features/jobs/presentation/pages/job_details_screen.dart';
import '../../features/jobs/presentation/pages/job_feed_page.dart';
import '../../features/jobs/presentation/pages/post_job_page.dart';
import '../../features/events/presentation/pages/discover_events_screen.dart';
import '../../features/events/presentation/pages/event_details_screen.dart';
import '../../features/events/presentation/pages/create_event_screen.dart';
import '../../features/events/presentation/pages/my_events_screen.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/connections/presentation/pages/invitation_manager_screen.dart';
import '../../features/connections/presentation/pages/connections_list_screen.dart';
import '../../features/posts/presentation/pages/post_details_screen.dart';
import '../../features/posts/presentation/pages/user_posts_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../models/BusinessModel.dart';
import '../../models/ChatModel.dart';
import '../../models/JobModel.dart';
import '../../models/connection/connection_models.dart';
import '../../models/post/post_model.dart';
import '../../models/user/user_model.dart';
import 'app_routes.dart';

/// Route-to-page mapping.
///
/// If a route requires arguments, this file also defines the expected
/// argument type and converts it to the target page constructor.
class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.navigation,
      page: () => const NavigationMenu(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
    ),
    // GetPage(
    //   name: AppRoutes.signup,
    //   page: () => const SignupScreen(),
    // ),
    GetPage(
      name: AppRoutes.signupAccount,
      page: () => const SignupAccountScreen(),
    ),
    GetPage(
      name: AppRoutes.signupEmail,
      page: () => const SignupEmailScreen(),
    ),
    GetPage(
      name: AppRoutes.signupOtp,
      page: () => const SignupOtpScreen(),
    ),
    GetPage(
      name: AppRoutes.verificationDocument,
      page: () => const VerificationDocumentScreen(),
    ),
    GetPage(
      name: AppRoutes.onboardingEducation,
      page: () => const OnboardingEducationScreen(),
    ),
    GetPage(
      name: AppRoutes.onboardingProfessional,
      page: () => const OnboardingProfessionalScreen(),
    ),
    GetPage(
      name: AppRoutes.onboardingPhone,
      page: () => const OnboardingPhoneScreen(),
    ),
    GetPage(
      name: AppRoutes.onboardingPhoto,
      page: () => const OnboardingPhotoScreen(),
    ),
    GetPage(
      name: AppRoutes.profileCreation,
      page: () {
        // Required argument: `UserApp`
        final user = Get.arguments as UserApp;
        return ProfileCreationScreen(user: user);
      },
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () {
        // Optional argument: `UserApp?`
        final user = Get.arguments as UserApp?;
        return ProfileScreen(currUser: user);
      },
    ),
    GetPage(
      name: AppRoutes.connectionsList,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final connections = args?['connections'] as List<ConnectionUserModel>? ??
            const <ConnectionUserModel>[];
        return ConnectionsListScreen(connections: connections);
      },
    ),
    GetPage(
      name: AppRoutes.inbox,
      page: () => const InboxScreen(),
    ),
    GetPage(
      name: AppRoutes.newMessage,
      page: () => const NewMessageScreen(),
    ),
    GetPage(
      name: AppRoutes.chat,
      page: () {
        // Expected arguments map:
        // { 'chat': ChatModel, 'initialMessage': String? }
        final args = Get.arguments as Map<String, dynamic>?;
        final chat = args?['chat'] as ChatModel;
        final initialMessage = args?['initialMessage'] as String?;
        return ChatScreen(chat: chat, initialMessage: initialMessage);
      },
    ),
    GetPage(
      name: AppRoutes.businessCreate,
      page: () => const CreateBusinessScreen(),
    ),
    GetPage(
      name: AppRoutes.businessDetails,
      page: () {
        // Required argument: business id
        final businessId = Get.arguments as String;
        return BusinessDetailsScreen(businessId: businessId);
      },
    ),
    GetPage(
      name: AppRoutes.businessEdit,
      page: () {
        // Required argument: full business model
        final business = Get.arguments as BusinessModel;
        return BusinessEditScreen(business: business);
      },
    ),
    GetPage(
      name: AppRoutes.collaborationRequests,
      page: () {
        // Required argument: business id
        final businessId = Get.arguments as String;
        return CollaborationRequestsScreen(businessId: businessId);
      },
    ),
    GetPage(
      name: AppRoutes.businessInterests,
      page: () {
        final businessId = Get.arguments as String;
        return BusinessInterestsScreen(businessId: businessId);
      },
    ),
    GetPage(
      name: AppRoutes.jobFeed,
      page: () => JobFeedPage(),
    ),
    GetPage(
      name: AppRoutes.jobDetails,
      page: () {
        // Required argument: `Job`
        final job = Get.arguments as Job;
        return JobDetailsPage(job: job);
      },
    ),
    GetPage(
      name: AppRoutes.jobPost,
      page: () => const PostJobPage(),
    ),
    GetPage(
      name: AppRoutes.postDetails,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final post = args?['post'] as PostModel?;
        final postId = args?['postId'] as int?;
        return PostDetailsScreen(initialPost: post, postId: postId);
      },
    ),
    GetPage(
      name: AppRoutes.userPosts,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return UserPostsScreen(
          userId: args?['userId'] as String? ?? '',
          userName: args?['userName'] as String? ?? 'User',
          isOwnProfile: args?['isOwnProfile'] as bool? ?? false,
        );
      },
    ),
    GetPage(
      name: AppRoutes.explore,
      page: () => const ExploreScreen(),
    ),
    GetPage(
      name: AppRoutes.invitationManager,
      page: () {
        final args = Get.arguments;
        final initialTab = args is Map ? (args['initialTab'] as int? ?? 0) : 0;
        return InvitationManagerScreen(initialTab: initialTab);
      },
    ),
    GetPage(
      name: AppRoutes.discoverEvents,
      page: () => const DiscoverEventsScreen(),
    ),
    GetPage(
      name: AppRoutes.eventDetails,
      page: () {
        final eventId = Get.arguments as String;
        return EventDetailsScreen(eventId: eventId);
      },
    ),
    GetPage(
      name: AppRoutes.eventCreate,
      page: () => const CreateEventScreen(),
    ),
    GetPage(
      name: AppRoutes.eventEdit,
      page: () {
        final eventId = Get.arguments as String;
        return CreateEventScreen(eventId: eventId);
      },
    ),
    GetPage(
      name: AppRoutes.eventMyEvents,
      page: () => const MyEventsScreen(),
    ),
  ];
}
