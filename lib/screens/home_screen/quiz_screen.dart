// lib/screens/quiz/quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/quiz_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class QuizScreen extends StatelessWidget {
  QuizScreen({super.key});

  final QuizController c = Get.put(QuizController());

  @override
  Widget build(BuildContext context) {
    const headerH = 240.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Obx(() {
        final finished = c.isFinished.value;
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Header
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
                        color: Color(0x1F000000),
                        blurRadius: 16,
                        offset: Offset(0, 6))
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ShapeBackdrop(seed: 131),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // top bar
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => Get.back(),
                                        icon: const Icon(
                                            Icons.arrow_back_ios_new_rounded,
                                            color: Colors.white),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        finished
                                            ? 'Your results'
                                            : 'Career quiz',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (!finished)
                                        Obx(() {
                                          final step =
                                              (c.currentIndex.value + 1);
                                          final total = c.questions.length;
                                          return Text(
                                            '$step / $total',
                                            style: const TextStyle(
                                                color: Colors.white70,
                                                fontWeight: FontWeight.w700),
                                          );
                                        }),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    finished
                                        ? "Great job! Here's what suits you."
                                        : "Answer honestly — it helps us guide you better.",
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.3),
                                  ),
                                  const SizedBox(height: 14),
                                  // progress
                                  if (!finished)
                                    Obx(() => ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          child: LinearProgressIndicator(
                                            value: c.progress.clamp(0.0, 1.0),
                                            minHeight: 8,
                                            backgroundColor:
                                                const Color(0x33FFFFFF),
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                                    Colors.white),
                                          ),
                                        )),
                                  if (finished) const SizedBox(height: 8),
                                  if (finished)
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: const [
                                        _HeaderChip('Personalized'),
                                        _HeaderChip('Role suggestions'),
                                        _HeaderChip('Next skills to learn'),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Body
            if (!finished)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                  child: _QuestionArea(controller: c),
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                  child: _ResultsArea(controller: c),
                ),
              ),
          ],
        );
      }),

      // ── Bottom actions
      bottomNavigationBar: Obx(() {
        final finished = c.isFinished.value;

        // ⬇️ Guard
        if (!finished && c.questions.isEmpty) {
          return const SizedBox.shrink();
        }

        if (finished) {
          return _ResultsFooter(controller: c);
        }
        final idx = c.currentIndex.value;
        final last = idx == c.questions.length - 1;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: idx == 0 ? null : c.previousQuestion,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: AppColors.primary),
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: c.canGoNext ? c.nextQuestion : null,
                    icon: Icon(
                      last ? Icons.flag_rounded : Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                    label: Text(last ? 'Finish' : 'Next'),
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
          ),
        );
      }),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// QUESTION AREA
/// ─────────────────────────────────────────────────────────────────────────
class _QuestionArea extends StatelessWidget {
  const _QuestionArea({required this.controller});
  final QuizController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // ⬇️ Guard: nothing fetched yet
      if (controller.questions.isEmpty) {
        return Material(
          color: Colors.white,
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                SizedBox(width: 12),
                Text('Loading quiz…'),
              ],
            ),
          ),
        );
      }

      final q = controller.questions[controller.currentIndex.value]; // now safe
      return Material(
        color: Colors.white,
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: _CategoryPill(text: categoryLabel(q.category))),
              const SizedBox(height: 10),
              Text(q.question, style: AppText.h1.copyWith(fontSize: 22)),
              const SizedBox(height: 16),
              ...List.generate(q.options.length, (i) {
                final isSelected = controller.selectedOption.value == i;
                return _OptionTile(
                  text: q.options[i],
                  selected: isSelected,
                  onTap: () => controller.selectOption(i),
                );
              }),
            ],
          ),
        ),
      );
    });
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? const Color(0xFF3B82F6) : AppColors.border,
          width: 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF9CA3AF),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: AppText.body.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// RESULTS AREA
/// ─────────────────────────────────────────────────────────────────────────
class _ResultsArea extends StatelessWidget {
  const _ResultsArea({required this.controller});
  final QuizController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value;
    if (res == null) {
      return const SizedBox.shrink();
    }

    // top category
    final top = res.topSorted.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // summary card
        Material(
          color: Colors.white,
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _ScoreBadge(pct: top.value.round()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You lean towards ${categoryLabel(top.key)}.',
                    style: AppText.h2.copyWith(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // bars for all categories
        Material(
          color: Colors.white,
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: QuizCategory.values.map((cat) {
                final pct =
                    (res.percentByCat[cat] ?? 0).clamp(0, 100).toDouble();
                return _CatBar(label: categoryLabel(cat), percent: pct);
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // suggested roles & skills
        Material(
          color: Colors.white,
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recommended roles', style: AppText.h2),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: -6,
                  children: controller
                      .recommendedRoles(top.key)
                      .map((r) => _ChipPill(text: r))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text('Skills to build next', style: AppText.h2),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: -6,
                  children: controller
                      .suggestedSkills(top.key)
                      .map((s) => _ChipPill(text: s))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CatBar extends StatelessWidget {
  const _CatBar({required this.label, required this.percent});
  final String label;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final pctStr = '${percent.round()}%';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(label, style: AppText.body)),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(width: 42, child: Text(pctStr, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.pct});
  final int pct;

  @override
  Widget build(BuildContext context) {
    final color = pct >= 75 ? const Color(0xFF16A34A) : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events_rounded, size: 18, color: color),
          const SizedBox(width: 6),
          Text('$pct%',
              style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _ChipPill extends StatelessWidget {
  const _ChipPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      backgroundColor: const Color(0xFFEFF6FF),
      shape: StadiumBorder(
          side: BorderSide(color: const Color(0xFF3B82F6).withOpacity(.5))),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF3B82F6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.category_outlined,
              size: 16, color: Color(0xFF1F6FEB)),
          const SizedBox(width: 6),
          Text(text,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Color(0xFF1F6FEB))),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip(this.text);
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

class _ResultsFooter extends StatelessWidget {
  const _ResultsFooter({required this.controller});
  final QuizController controller;

  void _retake() {
    // Soft reset without touching questions
    controller.currentIndex.value = 0;
    controller.selectedOption.value = -1;
    controller.result.value = null;
    controller.isFinished.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _retake,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retake quiz'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                ),
                label: const Text('Done'),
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
      ),
    );
  }
}
