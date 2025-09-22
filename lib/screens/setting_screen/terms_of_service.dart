// lib/screens/more/terms_of_service_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const headerH = 240.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: CustomScrollView(
        slivers: [
          // Gradient header
          SliverToBoxAdapter(
            child: Container(
              height: headerH,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, Color(0xFF3D8BFF)],
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(22)),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 16,
                      offset: Offset(0, 6))
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ShapeBackdrop(seed: 909),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Get.back(),
                                icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white),
                              ),
                              const SizedBox(width: 6),
                              const Text('Terms of Service',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18)),
                              const Spacer(),
                              const _HeaderBadge('Read carefully'),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'By using Plan Pro, you agree to these terms. Please review them for your rights and obligations.',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.25),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: -4,
                            children: const [
                              _HeaderPill('Transparent'),
                              _HeaderPill('Fair use'),
                              _HeaderPill('Secure'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: const [
                    _SectionCard(
                      title: 'Welcome',
                      icon: Icons.rule_folder_outlined,
                      child: Text(
                        'Please read these Terms of Service ("Terms") carefully before using the Plan Pro app. '
                        'By accessing or using the app, you agree to be bound by these Terms.',
                        style: AppText.body,
                      ),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '1) Use of the app',
                      icon: Icons.app_shortcut_outlined,
                      child: _Bullets(items: [
                        'Plan Pro provides career tools (resume & cover letters, roadmaps, quizzes, job matching, interview prep).',
                        'Use the app only for lawful purposes and in accordance with these Terms.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '2) User accounts & security',
                      icon: Icons.verified_user_outlined,
                      child: _Bullets(items: [
                        'You are responsible for maintaining the confidentiality of your account credentials.',
                        'Notify us immediately of any unauthorized use or security incident.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '3) Intellectual property',
                      icon: Icons.lightbulb_outline_rounded,
                      child: _Bullets(items: [
                        'All content, branding, and features are owned by Plan Pro and protected by applicable laws.',
                        'Do not copy, modify, or redistribute content without written permission.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '4) Limitation of liability',
                      icon: Icons.warning_amber_rounded,
                      child: _Bullets(items: [
                        'Plan Pro is provided “as is”. We do not guarantee job placement or specific outcomes.',
                        'We are not liable for indirect, incidental, or consequential damages arising from use of the app.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '5) Termination',
                      icon: Icons.block_rounded,
                      child: Text(
                        'We may suspend or terminate your access if you violate these Terms or misuse the app. '
                        'You may stop using the service at any time.',
                        style: AppText.body,
                      ),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '6) Changes to these Terms',
                      icon: Icons.update_rounded,
                      child: Text(
                        'We may update these Terms periodically. Continued use of the app after updates constitutes acceptance of the revised Terms.',
                        style: AppText.body,
                      ),
                    ),
                    SizedBox(height: 12),
                    _ContactCard(),
                    SizedBox(height: 20),
                    _FooterMeta(),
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

/// ─────────────────────────────────────────────────────────────────────────
/// Bits
/// ─────────────────────────────────────────────────────────────────────────
class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(
      {required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgCard,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: AppText.h2),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ]),
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(items.length, (i) {
        return Padding(
          padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.circle, size: 8, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(child: Text(items[i], style: AppText.body)),
            ],
          ),
        );
      }),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Questions?',
      icon: Icons.mail_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('If you have questions about these Terms, reach out to us.',
              style: AppText.body),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Get.snackbar('Help Center', 'help.planpro.app (coming soon)');
              },
              icon: const Icon(
                Icons.help_outline_rounded,
                color: Colors.white,
              ),
              label: const Text('Help Center'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterMeta extends StatelessWidget {
  const _FooterMeta();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Text(
            'By using Plan Pro you agree to these Terms and our Privacy Policy.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        SizedBox(height: 6),
        Text('Effective date: Aug 4, 2025',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        SizedBox(height: 4),
        Text('© 2025 Plan Pro. All rights reserved.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
