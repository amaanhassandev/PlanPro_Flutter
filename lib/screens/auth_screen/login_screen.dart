import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plan_pro/screens/auth_screen/forgot_password.dart';
import 'package:plan_pro/screens/auth_screen/sign_up_screen.dart';
import '../../controller/auth_controller.dart';
import '../../helper_functions/app_text.dart';
import '../../helper_functions/app_theme.dart';
import '../../helper_functions/shape_backdrop.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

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
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, Color(0xFF3D8BFF)],
                ),
              ),
              child: const ShapeBackdrop(seed: 11),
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
            alignment: Alignment(0, .1),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 520,
                // height adapt via content + scroll
              ),
              child: Material(
                elevation: 14,
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title
                      Text("Welcome back",
                          style: AppText.h1.copyWith(color: AppColors.ink)),
                      const SizedBox(height: 6),
                      Text("Log in to continue", style: AppText.body),

                      const SizedBox(height: 24),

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
                                onPressed: () => auth.passwordVisible.toggle(),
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
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Get.to(ForgotPasswordScreen()),
                          child: Text("Forgot password?", style: AppText.link),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Login button
                      Obx(() => ElevatedButton(
                            onPressed: auth.isLoading.value ? null : auth.login,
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
                                : Text("Login", style: AppText.button),
                          )),
                      const SizedBox(height: 16),

                      // Divider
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

                      // Google button w/ asset icon
                      OutlinedButton(
                        onPressed: auth.googleSignIn,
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
                            const Text("Continue with Google"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Create account
                      Center(
                        child: TextButton(
                          onPressed: () => Get.to(SignUpScreen()),
                          child: Text("Don't have an account? Create one",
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Icon(Icons.event_available, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Plan Pro",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
