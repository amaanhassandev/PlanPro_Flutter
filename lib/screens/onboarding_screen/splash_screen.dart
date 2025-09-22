import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const kPrimary = Color(0xFF1F6FEB);
  static const kGold = Color(0xFFC7A86D);

  @override
  Widget build(BuildContext context) {
    final c = Get.put(SplashController());
    final size = MediaQuery.of(context).size;
    final logoDiameter = size.width * 0.32; // responsive
    final clampedLogo = logoDiameter.clamp(90.0, 140.0);

    return Scaffold(
      body: Stack(
        children: [
          // Background
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF7F9FC), Color(0xFFEFF3F9)],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                // prevents overflow on small screens
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // shrink to fit
                  children: [
                    ScaleTransition(
                      scale: c.scale,
                      child: Container(
                        width: clampedLogo,
                        height: clampedLogo,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: kPrimary.withOpacity(0.15),
                              blurRadius: 24,
                              spreadRadius: 4,
                            ),
                          ],
                          gradient: const LinearGradient(
                            colors: [Colors.white, Color(0xFFF5F7FB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/logo/logo.png',
                            width: 72,
                            height: 72,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      "Plan Pro",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Your career journey starts here...",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 24),

                    // Loader
                    Obx(() {
                      final p = c.progress.value.clamp(0.0, 1.0);
                      return Column(
                        children: [
                          SizedBox(
                            width: 46,
                            height: 46,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: p,
                                  strokeWidth: 3.0,
                                  color: kPrimary,
                                  backgroundColor: Colors.black12,
                                ),
                                Center(
                                  child: Text(
                                    "${(p * 100).toInt()}%",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            p < .60 ? "Loading..." : "Almost there",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
