import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:get/get.dart';

/// Opens [AppRoutes.profile] for [userId], or own profile when it matches the
/// signed-in user.
void openUserProfile(
  String userId, {
  required String name,
  String photoUrl = '',
  String headline = '',
  String company = '',
}) {
  final id = userId.trim();
  if (id.isEmpty) return;

  final currentUserId = Get.isRegistered<NavigationController>()
      ? Get.find<NavigationController>().currentUser.value?.id.trim() ?? ''
      : '';

  if (id == currentUserId) {
    Get.toNamed(AppRoutes.profile);
    return;
  }

  Get.toNamed(
    AppRoutes.profile,
    arguments: UserApp(
      id: id,
      name: name,
      photoURL: photoUrl,
      headline: headline,
      company: company,
    ),
  );
}
