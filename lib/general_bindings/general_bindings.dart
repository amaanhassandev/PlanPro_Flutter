// lib/bindings/initial_binding.dart
import 'package:get/get.dart';
import 'package:plan_pro/controller/notification_controller.dart';

// Repositories
import '../controller/auth_controller.dart';
import '../controller/career_setup_controller.dart';

// Controllers
import '../firebase_repo/auth_repo.dart';
import '../firebase_repo/careerprofile_repo.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Repos
    Get.lazyPut<FirebaseAuthRepository>(() => FirebaseAuthRepository(),
        fenix: true);
    Get.lazyPut<CareerProfileRepository>(() => CareerProfileRepository(),
        fenix: true);

    // Controllers
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<CareerSetupController>(() => CareerSetupController(),
        fenix: true);
    Get.lazyPut<NotificationController>(() => NotificationController(),
        fenix: true);
  }
}
