// lib/controllers/splash_controller.dart
import 'dart:async';
import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:plan_pro/controller/onboarding_controller.dart';

// Screens
import 'package:plan_pro/screens/onboarding_screen/on_boarding_screen.dart';
import 'package:plan_pro/screens/auth_screen/login_screen.dart';
import 'package:plan_pro/screens/home_screen/home_screen.dart';
import '../firebase_repo/auth_repo.dart';
import '../screens/auth_screen/career_setup_intro_screen.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final _box = GetStorage();
  final FirebaseAuthRepository _repo = Get.find<FirebaseAuthRepository>();

  late final AnimationController pulseCtrl;
  late final Animation<double> scale; // 0.95 ↔ 1.05 after tween

  final progress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();

    pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    final curved = CurvedAnimation(parent: pulseCtrl, curve: Curves.easeInOut);
    scale = Tween<double>(begin: 0.95, end: 1.05).animate(curved);

    _startProgressAndRoute();
  }

  Future<void> _startProgressAndRoute() async {
    const totalMs = 1500; // snappier splash
    const tickMs = 30;
    final ticks = totalMs ~/ tickMs;

    for (int i = 0; i < ticks; i++) {
      await Future.delayed(const Duration(milliseconds: tickMs));
      progress.value = (i + 1) / ticks;
    }

    // 1) If logged in → decide by onboarding flag
    final user = _repo.currentUser;
    if (user != null) {
      final profile = await _repo.getUserProfile(user.uid);
      if (profile == null || !profile.onboardingComplete) {
        Get.offAll(() => const CareerSetupIntroScreen());
      } else {
        Get.offAll(() => HomeScreen());
      }
      return;
    }

    // 2) Not logged in → decide by first-time app onboarding
    final hasAppOnboarded = _box.read(OnboardingController.kOnboardKey) == true;
    if (hasAppOnboarded) {
      Get.offAll(() => LoginScreen());
    } else {
      Get.offAll(() => OnboardingScreen());
    }
  }

  @override
  void onClose() {
    pulseCtrl.dispose();
    super.onClose();
  }
}
