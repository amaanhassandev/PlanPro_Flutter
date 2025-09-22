// screens/auth_screen/forgot_password_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/auth_controller.dart';
import '../../helper_functions/app_text.dart';
import '../../helper_functions/app_theme.dart';
import '../../helper_functions/shape_backdrop.dart';
import 'reset_email_sent_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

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
              child: ShapeBackdrop(seed: 21),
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
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Reset password", style: AppText.h1),
                      const SizedBox(height: 6),
                      Text("Enter your email to receive a password reset link.",
                          style: AppText.body),
                      const SizedBox(height: 24),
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
                      const SizedBox(height: 18),
                      Obx(() => ElevatedButton(
                            onPressed: auth.isLoading.value
                                ? null
                                : () async {
                                    final email =
                                        auth.emailController.text.trim();
                                    await auth.sendPasswordReset(email);
                                    if (!auth.isLoading.value) {
                                      Get.to(() =>
                                          ResetEmailSentScreen(email: email));
                                    }
                                  },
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
                                : Text("Send reset link",
                                    style: AppText.button),
                          )),
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton(
                          onPressed: () => Get.back(),
                          child: Text("Back to login", style: AppText.link),
                        ),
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
                  Icon(Icons.lock_reset, color: Colors.white),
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
