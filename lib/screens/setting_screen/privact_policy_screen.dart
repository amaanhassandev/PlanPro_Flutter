// lib/screens/more/privacy_policy_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
                      offset: Offset(0, 6)),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ShapeBackdrop(seed: 808),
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
                              const Text(
                                'Privacy Policy',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18),
                              ),
                              const Spacer(),
                              const _HeaderBadge('Your data. Your control.'),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'We’re committed to protecting your personal information and being transparent about how we use it.',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.25),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: const [
                              _HeaderPill('No data selling'),
                              _HeaderPill('Secure by default'),
                              _HeaderPill('Clear controls'),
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
                      title: 'Introduction',
                      icon: Icons.privacy_tip_outlined,
                      child: Text(
                        'At Plan Pro, we are committed to protecting your personal information. '
                        'This Privacy Policy explains what we collect, how we use it, and your choices.',
                        style: AppText.body,
                      ),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '1. Information we collect',
                      icon: Icons.manage_search_outlined,
                      child: _Bullets(items: [
                        'Details you provide: name, email, resume, preferences, quiz answers.',
                        'Usage data to help us improve features and performance.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '2. How we use your information',
                      icon: Icons.auto_awesome_mosaic_outlined,
                      child: _Bullets(items: [
                        'Match you with relevant jobs and courses.',
                        'Personalize your dashboard, roadmaps, and recommendations.',
                        'Communicate updates, support, and important changes.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '3. Data sharing',
                      icon: Icons.handshake_outlined,
                      child: _Bullets(items: [
                        'We do NOT sell your data.',
                        'We may share limited data with trusted processors (e.g., AI analysis, job-matching services) under strict agreements.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '4. Security',
                      icon: Icons.lock_outline_rounded,
                      child: _Bullets(items: [
                        'Encryption in transit and secure storage practices.',
                        'Access controls and continuous monitoring to protect your data.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '5. Your rights',
                      icon: Icons.verified_user_outlined,
                      child: _Bullets(items: [
                        'Access, correct, or delete your data at any time.',
                        'Adjust preferences for emails and notifications.',
                      ]),
                    ),
                    SizedBox(height: 12),
                    _SectionCard(
                      title: '6. Changes to this policy',
                      icon: Icons.update_rounded,
                      child: Text(
                        'We may update this policy from time to time. We will notify you of any material changes.',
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
              Text(title, style: AppText.bodyBold),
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
      title: 'Contact & support',
      icon: Icons.mail_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Have questions about your privacy?', style: AppText.body),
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
        Text('Effective date: Aug 4, 2025',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        SizedBox(height: 4),
        Text('© 2025 Plan Pro. All rights reserved.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
