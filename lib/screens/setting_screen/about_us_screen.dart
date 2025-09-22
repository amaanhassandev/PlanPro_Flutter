// lib/screens/more/about_us_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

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
                  const ShapeBackdrop(seed: 707),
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
                                'About Plan Pro',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18),
                              ),
                              const Spacer(),
                              const _HeaderBadge('Career companion'),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                height: 60,
                                width: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFFFFF),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: const Color(0x44FFFFFF)),
                                ),
                                child: const Icon(Icons.work_outline_rounded,
                                    color: Colors.white, size: 30),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text('Plan Pro',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 26,
                                            letterSpacing: .3)),
                                    SizedBox(height: 4),
                                    Text(
                                      'Your all-in-one career planner — from exploration to employment.',
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          height: 1.2),
                                    ),
                                  ],
                                ),
                              ),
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

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: const [
                    _SectionCard(
                      title: 'Our mission',
                      icon: Icons.flag_outlined,
                      child: Text(
                        'To empower job seekers with intelligent tools and tailored resources that '
                        'streamline their career journey — discover paths, build job-ready assets, and land offers with confidence.',
                        style: AppText.body,
                      ),
                    ),
                    SizedBox(height: 12),
                    _WhatWeOffer(),
                    SizedBox(height: 12),
                    _WhyPlanPro(),
                    SizedBox(height: 12),
                    _ContactUs(),
                    SizedBox(height: 20),
                    _FooterNote(),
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

class _WhatWeOffer extends StatelessWidget {
  const _WhatWeOffer();

  static final _items = [
    (Icons.description_outlined, 'AI Resume & Cover Letter'),
    (Icons.timeline_outlined, 'Career Roadmaps'),
    (Icons.psychology_outlined, 'Skill & Interest Quizzes'),
    (Icons.work_outline_rounded, 'Smart Job Matches'),
    (Icons.forum_outlined, 'Mock Interviews'),
    (Icons.tips_and_updates_outlined, 'Daily Professional Tips'),
    (Icons.military_tech_outlined, 'Badges & Achievements'),
    (Icons.school_outlined, 'Curated Skill Courses'),
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'What we offer',
      icon: Icons.widgets_outlined,
      child: Column(
        children: [
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 56,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12),
            itemBuilder: (_, i) {
              final (icon, label) = _items[i];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F9FC),
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WhyPlanPro extends StatelessWidget {
  const _WhyPlanPro();

  static final _points = [
    ('All-in-one', 'Plan, prepare, and apply from one modern app.'),
    ('Practical', 'Templates, checklists, and guided steps that ship.'),
    ('Personalized', 'Roadmaps and tips adapt to your goals.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Why Plan Pro?',
      icon: Icons.star_outline_rounded,
      child: Column(
        children: List.generate(_points.length, (i) {
          final (title, desc) = _points[i];
          return Padding(
            padding: EdgeInsets.only(bottom: i == _points.length - 1 ? 0 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppText.body,
                      children: [
                        TextSpan(text: '$title  ', style: AppText.bodyBold),
                        TextSpan(text: desc),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ContactUs extends StatelessWidget {
  const _ContactUs();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Get in touch',
      icon: Icons.mail_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Questions, feedback, or partnerships?', style: AppText.body),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Get.snackbar('Website', 'planpro.app (coming soon)');
              },
              icon: const Icon(
                Icons.public_rounded,
                color: Colors.white,
              ),
              label: const Text('Visit website'),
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

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        SizedBox(height: 8),
        Text('Version 1.0.0',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        SizedBox(height: 6),
        Text('© 2025 Plan Pro. All rights reserved.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
