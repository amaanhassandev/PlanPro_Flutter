import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/onboarding_controller.dart';
import '../../model/onboarding_model.dart';

final onboardingPages = [
  OnboardingModel(
    image: 'assets/images/job.png',
    title: 'Find Your Dream Job',
    subtitle: 'Get matched with jobs that suit your skills and interests.',
  ),
  OnboardingModel(
    image: 'assets/images/career.png',
    title: 'Career Quizzes',
    subtitle: 'Discover your career path with our expert-designed quizzes.',
  ),
  OnboardingModel(
    image: 'assets/images/resume.png',
    title: 'Resume Builder',
    subtitle: 'Create professional resumes in minutes.',
  ),
  OnboardingModel(
    image: 'assets/images/interview.png',
    title: 'Interview Tips',
    subtitle: 'Ace your interviews with daily tips and practice questions.',
  ),
];

class OnboardingScreen extends StatelessWidget {
  OnboardingScreen({super.key});

  final controller = Get.put(OnboardingController());
  final pageController = PageController();

  // Brand colors
  static const Color kPrimary = Color(0xFF1F6FEB); // Next / Get Started
  static const Color kInactive = Color(0xFFBFC7D5); // dots inactive

  @override
  Widget build(BuildContext context) {
    final totalPages = onboardingPages.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.skip,
                child: const Text("Skip", style: TextStyle(fontSize: 16)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                onPageChanged: (index) => controller.currentPage.value = index,
                itemCount: totalPages,
                itemBuilder: (context, index) {
                  final page = onboardingPages[index];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Image.asset(page.image, height: 400),
                        const SizedBox(height: 30),
                        Text(
                          page.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          page.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  totalPages,
                  (index) => AnimatedContainer(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    duration: 300.milliseconds,
                    height: 8,
                    width: controller.currentPage.value == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: controller.currentPage.value == index
                          ? kPrimary
                          : kInactive,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(
                () => Row(
                  children: [
                    // Hide Back on first page
                    if (controller.currentPage.value > 0)
                      OutlinedButton(
                        onPressed: () =>
                            controller.previousPage(pageController),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: kPrimary, width: 1.2),
                          foregroundColor: kPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Back"),
                      )
                    else
                      const SizedBox.shrink(),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => controller.nextPage(
                        pageController,
                        totalPages,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        controller.currentPage.value == totalPages - 1
                            ? "Get Started"
                            : "Next",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
