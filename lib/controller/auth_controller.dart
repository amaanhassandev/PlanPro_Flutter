// lib/controllers/auth_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:plan_pro/helper_functions/snackbar_helper.dart';
import 'package:plan_pro/model/user_model.dart';
import 'package:plan_pro/screens/home_screen/home_screen.dart';

import 'package:plan_pro/screens/auth_screen/login_screen.dart';

import '../firebase_repo/auth_repo.dart';
import '../screens/auth_screen/career_setup_intro_screen.dart';

class AuthController extends GetxController {
  static const kLoggedInKey = 'loggedIn';

  final FirebaseAuthRepository _repo = Get.find<FirebaseAuthRepository>();
  final _box = GetStorage();

  // Text controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // UI state
  final isLoading = false.obs;
  final passwordVisible = false.obs;
  final confirmPasswordVisible = false.obs;

  void togglePasswordVisibility() => passwordVisible.toggle();
  void toggleConfirmPasswordVisibility() => confirmPasswordVisible.toggle();

  bool validateEmail(String email) {
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return regex.hasMatch(email);
  }

  Future<void> runWithLoading(Future<void> Function() task) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await task();
    } finally {
      isLoading.value = false;
    }
  }

  void _routeAfterAuth(UserProfile profile) {
    _box.write(kLoggedInKey, true);
    if (profile.onboardingComplete) {
      Get.offAll(() => HomeScreen());
    } else {
      Get.offAll(() => const CareerSetupIntroScreen());
    }
  }

  // ===== Actions =====

  /// Email + password login
  Future<void> login() async {
    final email = emailController.text.trim();
    final pass = passwordController.text;

    if (email.isEmpty || pass.isEmpty) {
      SnackbarHelper.error("Error", "Email and password are required");
      return;
    }
    if (!validateEmail(email)) {
      SnackbarHelper.warning("Invalid Email", "Please enter a valid email");
      return;
    }

    await runWithLoading(() async {
      try {
        final profile =
            await _repo.signInWithEmail(email: email, password: pass);
        SnackbarHelper.success("Welcome", "Logged in as ${profile.email}");
        _routeAfterAuth(profile);
      } catch (e) {
        SnackbarHelper.error("Login Failed", e.toString());
      }
    });
  }

  /// Google Sign-In
  Future<void> googleSignIn() async {
    await runWithLoading(() async {
      try {
        final profile = await _repo.signInWithGoogle();
        SnackbarHelper.success("Google Sign-In", "Welcome ${profile.name}");
        _routeAfterAuth(profile);
      } catch (e) {
        SnackbarHelper.error("Google Sign-In", "Error: $e");
      }
    });
  }

  /// Email sign up — new users always go to Career Setup (no flag check)
  Future<void> signUp() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final pass = passwordController.text;
    final cpass = confirmPasswordController.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty || cpass.isEmpty) {
      SnackbarHelper.error("Error", "All fields are required");
      return;
    }
    if (!validateEmail(email)) {
      SnackbarHelper.warning("Invalid Email", "Please enter a valid email");
      return;
    }
    if (pass.length < 6) {
      SnackbarHelper.warning(
          "Weak Password", "Password must be at least 6 characters");
      return;
    }
    if (pass != cpass) {
      SnackbarHelper.error("Error", "Passwords do not match");
      return;
    }

    await runWithLoading(() async {
      try {
        final profile = await _repo.signUpWithEmail(
          email: email,
          password: pass,
          name: name,
        );
        _box.write(kLoggedInKey, true);
        SnackbarHelper.success("Welcome, ${profile.name}",
            "Your account was created successfully.");
        // Always start career setup for brand-new users
        Get.offAll(() => const CareerSetupIntroScreen());
      } catch (e) {
        SnackbarHelper.error("Sign Up Failed", e.toString());
      }
    });
  }

  /// Send reset email
  Future<void> sendPasswordReset(String email) async {
    final trimmed = email.trim();
    if (!validateEmail(trimmed)) {
      SnackbarHelper.warning("Invalid Email", "Please enter a valid email");
      return;
    }
    await runWithLoading(() async {
      try {
        await _repo.sendPasswordResetEmail(trimmed);
        SnackbarHelper.success(
            "Success", "Password reset link sent to $trimmed");
      } catch (e) {
        SnackbarHelper.error("Reset Failed", e.toString());
      }
    });
  }

  /// Logout (also clears login flag)
  Future<void> logout() async {
    await _repo.signOut();
    _box.write(kLoggedInKey, false);
    Get.offAll(() => LoginScreen());
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
