import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/services/connectivity_service.dart';
import 'package:alconnect/features/connections/data/services/connection_services.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/notifications/data/services/notification_api_service.dart';
import 'package:alconnect/features/notifications/data/services/notification_feed_composer.dart';
import 'package:alconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:alconnect/features/notifications/presentation/services/notification_event_delegate.dart';
import 'package:alconnect/features/notifications/presentation/services/notification_navigation_service.dart';
import 'package:alconnect/services/TokenRefreshService.dart';
import 'package:alconnect/services/TokenService.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

import '../../features/business/presentation/controllers/business_controller.dart';
import '../../features/navigation/presentation/controller/navigation_controller.dart';
import '../../features/posts/presentation/controllers/post_controller.dart';
import '../../controllers/splash_controller.dart';
import '../../features/auth/data/services/auth_services.dart';
import '../../features/auth/data/services/email_verification_service.dart';
import '../../features/auth/data/services/onboarding_service.dart';
import '../../features/auth/presentation/controllers/auth_signup_controller.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/domain/usecases/logout_use_case.dart';
import '../../features/business/data/services/BusinessServices.dart';
import '../../features/chat/data/services/ChatService.dart';
import '../../features/chat/presentation/controllers/chat_controller.dart';
// import '../../services/ConnectionServices.dart';
import '../../features/jobs/data/services/JobServices.dart';
import '../../features/events/data/services/event_services.dart';
import '../../features/events/presentation/controllers/event_controller.dart';
import '../../services/NotificationService.dart';
import '../../features/posts/data/services/PostServices.dart';
import '../../services/SocketService.dart';

/// Global dependency graph for app startup.
///
/// `fenix: true` recreates lazily disposed instances on demand, which is
/// useful for controllers/services referenced across multiple routes.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<ConnectivityService>(ConnectivityService(), permanent: true);

    // Core dependencies
    Get.lazyPut<ITokenService>(() => TokenService(), fenix: true);
    Get.lazyPut<ITokenRefreshService>(
      () => TokenRefreshService(tokenService: Get.find<ITokenService>()),
      fenix: true,
    );
    Get.lazyPut<ApiService>(
      () => ApiService(
        tokenService: Get.find<ITokenService>(),
        refreshService: Get.find<ITokenRefreshService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<FirebaseMessaging>(() => FirebaseMessaging.instance,
        fenix: true);

    // Service abstractions
    Get.lazyPut<IAuthService>(
      () => AuthServices(
        apiService: Get.find<ApiService>(),
        tokenService: Get.find<ITokenService>(),
        notificationService: Get.find<INotificationService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<IEmailVerificationService>(
      () => EmailVerificationService(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<IOnboardingService>(
      () => OnboardingService(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<AuthSignupController>(() => AuthSignupController(), fenix: true);
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(authServices: Get.find<AuthServices>()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: Get.find<AuthRemoteDataSource>(),
      ),
      fenix: true,
    );
    Get.lazyPut<LoginUseCase>(
      () => LoginUseCase(remoteDataSource: Get.find<AuthRemoteDataSource>()),
      fenix: true,
    );
    Get.lazyPut<LogoutUseCase>(
      () => LogoutUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );
    Get.lazyPut<IBusinessService>(
      () => BusinessServices(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<IPostService>(
      () => PostServices(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<IConnectionService>(
      () => ConnectionServices(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<INotificationApiService>(
      () => NotificationApiService(apiService: Get.find<ApiService>()),
      fenix: true,
    );
    Get.lazyPut<NotificationFeedComposer>(
      () => NotificationFeedComposer(connectionService: Get.find<IConnectionService>()),
      fenix: true,
    );
    Get.lazyPut<NotificationNavigationService>(
      () => NotificationNavigationService(),
      fenix: true,
    );
    Get.lazyPut<INotificationEventDelegate>(
      () => NotificationEventDelegate(
        navigationService: Get.find<NotificationNavigationService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<INotificationService>(
      () => NotificationService(
        messaging: Get.find<FirebaseMessaging>(),
        apiService: Get.find<ApiService>(),
        tokenService: Get.find<ITokenService>(),
        eventDelegate: Get.find<INotificationEventDelegate>(),
      ),
      fenix: true,
    );

    // Optional concrete aliases for existing callsites.
    Get.lazyPut<AuthServices>(
      () => Get.find<IAuthService>() as AuthServices,
      fenix: true,
    );
    Get.lazyPut<BusinessServices>(
      () => Get.find<IBusinessService>() as BusinessServices,
      fenix: true,
    );
    Get.lazyPut<PostServices>(
      () => Get.find<IPostService>() as PostServices,
      fenix: true,
    );
    Get.lazyPut<ConnectionServices>(
      () => Get.find<IConnectionService>() as ConnectionServices,
      fenix: true,
    );
    Get.lazyPut<NotificationApiService>(
      () => Get.find<INotificationApiService>() as NotificationApiService,
      fenix: true,
    );
    Get.lazyPut<NotificationService>(
      () => Get.find<INotificationService>() as NotificationService,
      fenix: true,
    );
    Get.lazyPut<ChatService>(
      () => ChatService(
        apiService: Get.find<ApiService>(),
        tokenService: Get.find<ITokenService>(),
        tokenRefreshService: Get.find<ITokenRefreshService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<SocketService>(
      () => SocketService(tokenService: Get.find<ITokenService>()),
      fenix: true,
    );
    Get.lazyPut<JobServices>(
      () => JobServices(apiService: Get.find<ApiService>()),
      fenix: true,
    );

    final eventServices = EventServices(apiService: Get.find<ApiService>());
    Get.put<EventServices>(eventServices, permanent: true);
    Get.put<EventController>(
      EventController(eventServices: eventServices),
      permanent: true,
    );

    // Controllers
    Get.lazyPut<BusinessController>(
      () => BusinessController(service: Get.find<IBusinessService>()),
      fenix: true,
    );
    Get.lazyPut<SplashController>(() => SplashController(), fenix: true);
    Get.put<NavigationController>(
      NavigationController(
        authServices: Get.find<IAuthService>(),
        notificationService: Get.find<INotificationService>(),
      ),
      permanent: true,
    );
    Get.lazyPut<PostController>(
      () => PostController(postServices: Get.find<IPostService>()),
      fenix: true,
    );
    Get.lazyPut<ConnectionController>(
      () => ConnectionController(service: Get.find<IConnectionService>()),
      fenix: true,
    );
    Get.lazyPut<NotificationController>(
      () => NotificationController(
        notificationService: Get.find<INotificationApiService>(),
        feedComposer: Get.find<NotificationFeedComposer>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ChatController>(
      () => ChatController(
        chatService: Get.find<ChatService>(),
        socketService: Get.find<SocketService>(),
        tokenService: Get.find<ITokenService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ExploreController>(
      () => ExploreController(
        jobServices: Get.find<JobServices>(),
        businessService: Get.find<IBusinessService>(),
      ),
      fenix: true,
    );
  }
}
