// screens/auth_screen/sign_up_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/auth_controller.dart';
import '../../helper_functions/app_text.dart';
import '../../helper_functions/app_theme.dart';
import '../../helper_functions/shape_backdrop.dart';
import 'login_screen.dart';
// import 'career_setup_intro_screen.dart'; // next step (we'll create later)

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topHeight = size.height * 0.42;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Stack(
        children: [
          // Top brand area with shapes
          SizedBox(
            height: topHeight,
            width: double.infinity,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, Color(0xFF3D8BFF)],
                ),
              ),
              child: ShapeBackdrop(seed: 31),
            ),
          ),

          // Bottom fill
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: size.height - topHeight + 16,
              color: AppColors.bgLight,
            ),
          ),

          // Card
          Align(
            alignment: const Alignment(0, .1),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Material(
                elevation: 14,
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Create account", style: AppText.h1),
                      const SizedBox(height: 6),
                      Text("Sign up to get started", style: AppText.body),

                      const SizedBox(height: 24),

                      // Full name
                      TextField(
                        controller: auth.nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: "Full name",
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextField(
                        controller: auth.emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: "Email",
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      Obx(() => TextField(
                            controller: auth.passwordController,
                            obscureText: !auth.passwordVisible.value,
                            decoration: InputDecoration(
                              labelText: "Password",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: auth.togglePasswordVisibility,
                                icon: Icon(
                                  auth.passwordVisible.value
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: AppColors.border),
                              ),
                            ),
                          )),
                      const SizedBox(height: 16),

                      // Confirm Password
                      Obx(() => TextField(
                            controller: auth.confirmPasswordController,
                            obscureText: !auth.confirmPasswordVisible.value,
                            decoration: InputDecoration(
                              labelText: "Confirm password",
                              prefixIcon: const Icon(Icons.lock_reset_outlined),
                              suffixIcon: IconButton(
                                onPressed: auth.toggleConfirmPasswordVisibility,
                                icon: Icon(
                                  auth.confirmPasswordVisible.value
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: AppColors.border),
                              ),
                            ),
                          )),

                      const SizedBox(height: 10),
                      Text(
                        "By creating an account you agree to our Terms of Service and Privacy Policy.",
                        style: AppText.body.copyWith(fontSize: 13),
                      ),

                      const SizedBox(height: 16),

                      // Sign up button
                      Obx(() => ElevatedButton(
                            onPressed:
                                auth.isLoading.value ? null : auth.signUp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: auth.isLoading.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 3, color: Colors.white),
                                  )
                                : Text("Sign up", style: AppText.button),
                          )),

                      const SizedBox(height: 14),

                      // OR divider
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Text("or",
                                style: AppText.body.copyWith(fontSize: 14)),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Sign up with Google
                      Obx(() => OutlinedButton(
                            onPressed:
                                auth.isLoading.value ? null : auth.googleSignIn,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              foregroundColor: AppColors.ink,
                              backgroundColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/icons/google.png',
                                  height: 40,
                                  width: 40,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.login, size: 20),
                                ),
                                const SizedBox(width: 10),
                                const Text("Sign up with Google"),
                              ],
                            ),
                          )),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton(
                          onPressed: () => Get.off(() => LoginScreen()),
                          child: Text("Already have an account? Login",
                              style: AppText.link),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Top app name overlay for continuity
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: const [
                  Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text("Plan Pro",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
