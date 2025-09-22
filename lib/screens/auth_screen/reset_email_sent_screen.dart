// screens/auth_screen/reset_email_sent_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/auth_controller.dart';
import '../../helper_functions/app_text.dart';
import '../../helper_functions/app_theme.dart';
import '../../helper_functions/shape_backdrop.dart';

import 'forgot_password.dart';
import 'login_screen.dart';

class ResetEmailSentScreen extends StatelessWidget {
  final String email;
  const ResetEmailSentScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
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
              child: ShapeBackdrop(seed: 22),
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
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.mark_email_read_rounded,
                          size: 64, color: AppColors.primary),
                      const SizedBox(height: 14),
                      Text("Check your email",
                          style: AppText.h1, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(
                        "We sent a password reset link to\n$email\nFollow the instructions to reset your password.",
                        style: AppText.body,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),

                      // Continue to login
                      ElevatedButton(
                        onPressed: () => Get.offAll(() => LoginScreen()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: Text("Continue to login", style: AppText.button),
                      ),
                      const SizedBox(height: 12),

                      // Resend
                      Obx(() => OutlinedButton(
                            onPressed: auth.isLoading.value
                                ? null
                                : () async {
                                    await auth.sendPasswordReset(email);
                                  },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              foregroundColor: AppColors.ink,
                              backgroundColor: Colors.white,
                            ),
                            child: auth.isLoading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2.6),
                                  )
                                : const Text("Resend email"),
                          )),

                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () =>
                            Get.off(() => const ForgotPasswordScreen()),
                        child:
                            Text("Use a different email", style: AppText.link),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Top app name overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: const [
                  Icon(Icons.email_rounded, color: Colors.white),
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
