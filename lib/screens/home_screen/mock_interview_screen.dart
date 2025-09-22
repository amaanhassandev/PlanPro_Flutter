// mock_interview_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/mock_interview_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class MockInterviewScreen extends StatefulWidget {
  const MockInterviewScreen({super.key});

  @override
  State<MockInterviewScreen> createState() => _MockInterviewScreenState();
}

class _MockInterviewScreenState extends State<MockInterviewScreen> {
  final MockInterviewController c = Get.put(MockInterviewController());
  final TextEditingController _answerCtrl = TextEditingController();
  String? _lastQuestionId;

  @override
  void initState() {
    super.initState();
    // Default role on first open
    if (c.roleKey.value == null && c.roles.isNotEmpty) {
      c.selectRole(c.roles.first.key);
    }
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const headerH = 230.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Obx(() {
        final role = c.selectedRole;
        final q = c.currentQuestion;

        // When question changes, pre-fill answer once (no rebuild loop)
        if (q != null && q.id != _lastQuestionId) {
          _lastQuestionId = q.id;
          _answerCtrl.text = c.answers[q.id] ?? '';
        }

        return RefreshIndicator(
          onRefresh: () async =>
              Future.delayed(const Duration(milliseconds: 350)),
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                        color: AppColors.shadow,
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      )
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
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () => Get.back(),
                                          icon: const Icon(
                                            Icons.arrow_back_ios_new_rounded,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Interview',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          tooltip: 'Shuffle questions',
                                          onPressed: () => c.shuffleQuestions(),
                                          icon: const Icon(
                                              Icons.shuffle_rounded,
                                              color: Colors.white),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    _RoleSelector(controller: c),
                                    const SizedBox(height: 12),
                                    // Progress
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: c.progress,
                                        minHeight: 6,
                                        backgroundColor:
                                            const Color(0x33FFFFFF),
                                        valueColor:
                                            const AlwaysStoppedAnimation(
                                                Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Mini stats
                              _MiniStatCard(
                                title: 'Progress',
                                value: '${(c.progress * 100).round()}%',
                                icon: Icons.flag_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Main Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Material(
                      color: Colors.white,
                      elevation: 10,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: role == null
                            ? const _EmptyState()
                            : (c.isFinished.value
                                ? _FinishedPanel(
                                    controller: c,
                                    onReviewJump: (i) => c.jumpTo(i))
                                : _QuestionPanel(
                                    controller: c,
                                    answerCtrl: _answerCtrl,
                                  )),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      // Footer actions
      bottomNavigationBar: Obx(() {
        if (c.selectedRole == null) return const SizedBox.shrink();
        if (c.isFinished.value) {
          return _FinishFooter(onRestart: () => c.restartInterview());
        }
        final canBack = c.currentIndex.value > 0;
        final label = c.nextButtonLabel;
        return _QuestionFooter(
          canBack: canBack,
          isSubmitting: c.isSubmitting.value,
          nextLabel: label,
          onBack: () => c.previousQuestion(),
          onNext: () async {
            final txt = _answerCtrl.text.trim();
            if (txt.isEmpty) {
              Get.snackbar('Answer required',
                  'Please type your answer before continuing.',
                  snackPosition: SnackPosition.BOTTOM);
              return;
            }
            await c.submitAnswer(txt);
            // If just finished, the panel switches automatically via Obx
          },
        );
      }),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Widgets
/// ─────────────────────────────────────────────────────────────────────────

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({required this.controller});
  final MockInterviewController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: DropdownButtonHideUnderline(
        child: Obx(() {
          final roleList = controller.roles; // RxList
          final hasRoles = roleList.isNotEmpty;

          String? value;
          if (hasRoles) {
            final selected = controller.roleKey.value;
            final keys = roleList.map((r) => r.key).toList();
            value = (selected != null && keys.contains(selected))
                ? selected
                : keys.first;
          }

          return DropdownButton<String>(
            value: value,
            isExpanded: true,
            icon: const Icon(Icons.expand_more_rounded, color: Colors.white),
            dropdownColor: AppColors.primary,
            hint: const Text(
              'Select role',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            items: roleList
                .map(
                  (r) => DropdownMenuItem<String>(
                    value: r.key,
                    child: Text(
                      r.label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                )
                .toList(),
            onChanged: hasRoles
                ? (v) {
                    if (v != null) controller.selectRole(v);
                  }
                : null,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          );
        }),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard(
      {required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 110,
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Select a role to begin your mock interview.',
              style: AppText.body,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPanel extends StatelessWidget {
  const _QuestionPanel({required this.controller, required this.answerCtrl});
  final MockInterviewController controller;
  final TextEditingController answerCtrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Read reactive state inside Obx so changes trigger rebuilds
      final role = controller.selectedRole;
      final q = controller.currentQuestion;

      // 1) No role picked yet
      if (role == null) {
        return _InfoCard(
          icon: Icons.work_outline,
          text: 'Select a role to start your mock interview.',
        );
      }

      // 2) While fetching questions
      if (controller.isLoadingQuestions.value) {
        return const _LoadingCard(text: 'Loading questions…');
      }

      // 3) Error / empty states while/after fetch
      if (role.bank.isEmpty || q == null) {
        final err = controller.loadError.value;
        if (err != null && err.isNotEmpty) {
          return _ErrorCard(
            message: err,
            onRetry: () => controller.selectRole(role.key), // re-fetch
          );
        }
        return _InfoCard(
          icon: Icons.help_outline,
          text: 'No questions available for this role.',
          actionLabel: 'Retry',
          onAction: () => controller.selectRole(role.key),
        );
      }

      // 4) Safe to render the real panel
      final idx = controller.currentIndex.value + 1;
      final total = role.bank.length;
      final analysis = controller.analyses[q.id];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text('Q $idx of $total', style: AppText.bodyBold),
              ),
              const SizedBox(width: 10),
              _DifficultyPill(diff: q.difficulty),
              const Spacer(),
              if (analysis != null) _ScoreChip(score: analysis.score),
            ],
          ),
          const SizedBox(height: 14),

          // Question text
          Text(q.prompt, style: AppText.h1.copyWith(fontSize: 22)),
          const SizedBox(height: 8),

          // Hints / keywords
          if (q.hints.isNotEmpty || q.keywords.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ...q.hints.map((h) => _ChipBadge(
                      icon: Icons.lightbulb_outline,
                      label: h,
                      color: const Color(0xFFEFF6FF),
                      border: const Color(0xFF3B82F6),
                    )),
                ...q.keywords.map((k) => _ChipBadge(
                      icon: Icons.sell_outlined,
                      label: k,
                      color: const Color(0xFFF3F4F6),
                      border: AppColors.border,
                    )),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (q.sample != null)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.menu_book_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Tip: ${q.sample!}', style: AppText.muted)),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Answer field
          _AnswerField(controller: controller, textCtrl: answerCtrl),

          const SizedBox(height: 14),

          // Analysis (after submit)
          if (analysis != null) _AnalysisCard(analysis: analysis),
        ],
      );
    });
  }
}

class _AnswerField extends StatefulWidget {
  const _AnswerField({required this.controller, required this.textCtrl});
  final MockInterviewController controller;
  final TextEditingController textCtrl;

  @override
  State<_AnswerField> createState() => _AnswerFieldState();
}

class _AnswerFieldState extends State<_AnswerField> {
  int _words = 0;

  @override
  void initState() {
    super.initState();
    _calc();
    widget.textCtrl.addListener(_calc);
  }

  @override
  void didUpdateWidget(covariant _AnswerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textCtrl != widget.textCtrl) {
      oldWidget.textCtrl.removeListener(_calc);
      widget.textCtrl.addListener(_calc);
      _calc();
    }
  }

  void _calc() {
    final w = widget.textCtrl.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .length;
    if (w != _words) {
      setState(() => _words = w);
    }
  }

  @override
  void dispose() {
    widget.textCtrl.removeListener(_calc);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.textCtrl,
          minLines: 6,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Type your answer here… (aim for ~90–220 words)',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(
              _words >= 90 && _words <= 220
                  ? Icons.check_circle
                  : Icons.info_outline,
              size: 16,
              color: _words >= 90 && _words <= 220
                  ? AppColors.success
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              '$_words words • Ideal 90–220',
              style: AppText.muted,
            ),
          ],
        ),
      ],
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard({required this.analysis});
  final MIAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score + rubric
          Row(
            children: [
              _ScoreDonut(score: analysis.score),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    _RubricBar(
                        label: 'Structure',
                        value: analysis.rubric['structure'] ?? 0),
                    _RubricBar(
                        label: 'Relevance',
                        value: analysis.rubric['relevance'] ?? 0),
                    _RubricBar(
                        label: 'Clarity',
                        value: analysis.rubric['clarity'] ?? 0),
                    _RubricBar(
                        label: 'Impact', value: analysis.rubric['impact'] ?? 0),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // lists
          if (analysis.positives.isNotEmpty) ...[
            const _SubTitle('What you did well'),
            const SizedBox(height: 6),
            ...analysis.positives.map((p) => _Bullet(text: p)),
            const SizedBox(height: 10),
          ],
          if (analysis.improvements.isNotEmpty) ...[
            const _SubTitle('How to improve'),
            const SizedBox(height: 6),
            ...analysis.improvements.map((p) => _Bullet(text: p)),
            const SizedBox(height: 10),
          ],
          if (analysis.flags.isNotEmpty) ...[
            const _SubTitle('Attention'),
            const SizedBox(height: 6),
            ...analysis.flags.map((p) => _Bullet(text: p, warn: true)),
          ],
        ],
      ),
    );
  }
}

class _QuestionFooter extends StatelessWidget {
  const _QuestionFooter({
    required this.canBack,
    required this.isSubmitting,
    required this.nextLabel,
    required this.onBack,
    required this.onNext,
  });

  final bool canBack;
  final bool isSubmitting;
  final String nextLabel;
  final VoidCallback onBack;
  final VoidCallback onNext;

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
                onPressed: canBack ? onBack : null,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isSubmitting ? null : onNext,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(
                        Icons.navigate_next_rounded,
                        color: Colors.white,
                      ),
                label: Text(isSubmitting ? 'Checking…' : nextLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinishFooter extends StatelessWidget {
  const _FinishFooter({required this.onRestart});
  final VoidCallback onRestart;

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
                onPressed: onRestart,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Restart'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.done_all_rounded),
                label: const Text('Done'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinishedPanel extends StatelessWidget {
  const _FinishedPanel({required this.controller, required this.onReviewJump});
  final MockInterviewController controller;
  final ValueChanged<int> onReviewJump;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // While server is analyzing, show a blocking loader
      if (controller.isEvaluating.value) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Analyzing your answers…',
                  style: AppText.bodyBold,
                ),
              ),
            ],
          ),
        );
      }

      // After analysis is done, show results
      final role = controller.selectedRole!;
      final qs = role.bank;
      // Prefer server overall score if available
      final eval = controller.serverEvaluation.value;
      final avg = eval?.overallScore ??
          (qs.isEmpty
              ? 0
              : (qs
                          .map((q) => controller.analyses[q.id]?.score ?? 0)
                          .reduce((a, b) => a + b) /
                      qs.length)
                  .round());

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Great work!', style: AppText.h1.copyWith(fontSize: 22)),
          const SizedBox(height: 6),
          Text('You completed the ${role.label} mock interview.',
              style: AppText.body),
          const SizedBox(height: 14),
          Row(
            children: [
              _ScoreDonut(score: avg),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Average score', style: AppText.bodyBold),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: (avg / 100).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE5E7EB),
                        valueColor: AlwaysStoppedAnimation(
                          avg >= 70 ? AppColors.success : AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        eval?.summary.isNotEmpty == true
                            ? eval!.summary
                            : (avg >= 85
                                ? 'Excellent! Ready for real interviews.'
                                : (avg >= 70
                                    ? 'Good job! Tweak a few answers.'
                                    : 'Keep practicing. Review the feedback.')),
                        style: AppText.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Review answers list (now using analyses that were overridden by server)
          const _SubTitle('Review answers'),
          const SizedBox(height: 8),
          ...List.generate(qs.length, (i) {
            final q = qs[i];
            final score = controller.analyses[q.id]?.score;
            return InkWell(
              onTap: () => onReviewJump(i),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 34,
                      width: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text('${i + 1}', style: AppText.bodyBold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(q.prompt,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    if (score != null) _ScoreChip(score: score),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.black54),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    });
  }
}

/// Small bits

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({required this.diff});
  final QDifficulty diff;

  Color _color() {
    switch (diff) {
      case QDifficulty.easy:
        return const Color(0xFF16A34A);
      case QDifficulty.medium:
        return const Color(0xFFF59E0B);
      case QDifficulty.hard:
        return const Color(0xFFEF4444);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 16, color: _color()),
          const SizedBox(width: 6),
          Text(qDifficultyLabel(diff),
              style: AppText.bodyBold.copyWith(color: _color())),
        ],
      ),
    );
  }
}

class _ChipBadge extends StatelessWidget {
  const _ChipBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.border,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ScoreDonut extends StatelessWidget {
  const _ScoreDonut({required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    final pct = (score / 100).clamp(0.0, 1.0);
    final good = score >= 70;
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: 1,
            strokeWidth: 10,
            valueColor: const AlwaysStoppedAnimation(Color(0xFFE5E7EB)),
          ),
          CircularProgressIndicator(
            value: pct,
            strokeWidth: 10,
            valueColor: AlwaysStoppedAnimation(
                good ? AppColors.success : AppColors.accent),
            backgroundColor: Colors.transparent,
          ),
          Text(
            '$score%',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _RubricBar extends StatelessWidget {
  const _RubricBar({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: AppText.muted)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFE5E7EB),
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubTitle extends StatelessWidget {
  const _SubTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppText.bodyBold);
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, this.warn = false});
  final String text;
  final bool warn;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warn ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            color: warn ? AppColors.accent : AppColors.success,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.score});
  final int score;

  Color _color() {
    if (score >= 85) return AppColors.success;
    if (score >= 70) return AppColors.primary;
    return AppColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    final c = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insights_rounded, size: 14, color: c),
          const SizedBox(width: 6),
          Text(
            '$score%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(text, style: AppText.body),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(
      {required this.icon,
      required this.text,
      this.actionLabel,
      this.onAction});
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppText.body)),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE11D48)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFE11D48)),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: AppText.body)),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
