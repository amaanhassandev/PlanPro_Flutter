import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/resume_analysis_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart'; // optional bg shapes
import '../../helper_functions/snackbar_helper.dart';

class ResumeAnalysisScreen extends StatelessWidget {
  ResumeAnalysisScreen({super.key});

  final ResumeAnalysisController c = Get.put(ResumeAnalysisController());

  @override
  Widget build(BuildContext context) {
    const headerH = 300.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async =>
            Future.delayed(const Duration(milliseconds: 300)),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // HEADER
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
                    const ShapeBackdrop(seed: 88),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Left: title, role selector, quick chips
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
                                            color: Colors.white),
                                      ),
                                      const SizedBox(width: 6),
                                      const Text('Resume analysis',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800)),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'History',
                                        onPressed: _openHistory,
                                        icon: const Icon(Icons.history_rounded,
                                            color: Colors.white),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Role dropdown
                                ],
                              ),
                            ),
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.center, // not stretch
                              children: [
                                // Left side: chips
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: const [
                                        _HeaderChip('ATS-friendly'),
                                        _HeaderChip('Keyword match'),
                                        _HeaderChip('Actionable tips'),
                                      ],
                                    ),
                                  ),
                                ),

                                // Right side: progress/mini box
                                SizedBox(
                                  width: 140,
                                  child: Obx(() {
                                    final p = c.progress.value;
                                    final st = c.stage.value;
                                    final analyzing = c.isAnalyzing.value;

                                    if (!analyzing) {
                                      return const _MiniBox(
                                          label: 'Ready', valueText: '—');
                                    }
                                    return _ProgressMini(
                                        stage: st, progress: p);
                                  }),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // UPLOAD / FILE CARD
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Obx(() {
                    final uploaded = c.isUploaded.value;
                    return uploaded
                        ? _FileCard(controller: c)
                        : _UploadCard(controller: c);
                  }),
                ),
              ),
            ),

            // ANALYSIS PROGRESS STRIP (when analyzing)
            SliverToBoxAdapter(
              child: Obx(() {
                if (!c.isAnalyzing.value) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _ProgressStrip(controller: c),
                );
              }),
            ),

            // RESULTS
            SliverToBoxAdapter(
              child: Obx(() {
                final res = c.result.value;
                if (res == null) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                    child: _EmptyState(
                        uploaded: c.isUploaded.value, onAnalyze: c.analyze),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                  child: Column(
                    children: [
                      _SummaryCard(controller: c),
                      const SizedBox(height: 12),
                      _SectionScoresCard(controller: c),
                      const SizedBox(height: 12),
                      _AtsChecksCard(controller: c),
                      const SizedBox(height: 12),
                      _KeywordsCard(controller: c),
                      const SizedBox(height: 12),
                      _SuggestionsCard(controller: c),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),

      // FOOTER ACTIONS
      bottomNavigationBar: Obx(() {
        final uploaded = c.isUploaded.value;
        final analyzing = c.isAnalyzing.value;
        final hasResult = c.result.value != null;

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border))),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: analyzing
                        ? null
                        : () => uploaded ? c.reset() : c.pickFile(),
                    icon: Icon(uploaded
                        ? Icons.restart_alt_rounded
                        : Icons.upload_rounded),
                    label: Text(uploaded ? 'Reset' : 'Upload'),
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
                    onPressed: (!uploaded || analyzing)
                        ? null
                        : (hasResult ? c.reAnalyze : c.analyze),
                    icon: analyzing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(
                            Icons.analytics_outlined,
                            color: Colors.white,
                          ),
                    label: Text(analyzing
                        ? 'Analyzing…'
                        : (hasResult ? 'Re-analyze' : 'Analyze now')),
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

  // ─────────────────────────────────────────────────────────────────────────
  // History bottom sheet
  // ─────────────────────────────────────────────────────────────────────────
  void _openHistory() {
    final controller = Get.find<ResumeAnalysisController>();
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return SafeArea(
          child: Obx(() {
            final items = controller.history;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      height: 4,
                      width: 44,
                      decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(999))),
                  const SizedBox(height: 12),
                  const Text('Past analyses',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('No history yet.', style: AppText.muted),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final d = items[i];
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 0),
                            leading: const Icon(Icons.description_outlined,
                                color: AppColors.primary),
                            title: Text('${d.role} — ${d.fileName}',
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                                '${d.createdAt.toLocal()}'.split('.').first,
                                style: AppText.muted),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => controller.deleteReport(d.id),
                            ),
                            onTap: () {
                              controller.result.value = d.result;
                              Navigator.pop(Get.context!);
                              SnackbarHelper.info('Loaded', 'Report loaded.');
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Bits
/// ─────────────────────────────────────────────────────────────────────────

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

class _MiniBox extends StatelessWidget {
  const _MiniBox({required this.label, required this.valueText});
  final String label;
  final String valueText;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 120,
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.query_stats_outlined, color: Colors.white),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(valueText,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ProgressMini extends StatelessWidget {
  const _ProgressMini({required this.stage, required this.progress});
  final String stage;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return Container(
      width: 160,
      height: 120,
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Analyzing',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(stage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    color: Colors.white,
                    backgroundColor: const Color(0x44FFFFFF),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('$pct%',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Upload card
class _UploadCard extends StatelessWidget {
  const _UploadCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: icon + text
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.upload_file_rounded,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Upload your resume PDF to get ATS analysis, keyword match insights, and actionable suggestions.',
                    style: AppText.body.copyWith(
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Bottom: Upload button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.pickFile,
                icon: const Icon(Icons.upload_rounded, color: Colors.white),
                label: const Text(
                  'Upload Resume',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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

/// File card (after upload)
class _FileCard extends StatelessWidget {
  const _FileCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Obx(() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: icon + file info
              Row(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F9EF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: Color(0xFF16A34A),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.fileName.value,
                          style: AppText.bodyBold.copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${controller.fileSizeKB.value} KB • Target: ${controller.selectedRole.value}',
                          style: AppText.muted.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Remove button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: controller.reset,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Remove File'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade400),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Progress strip (full card)
class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Obx(() {
          final p = controller.progress.value;
          final st = controller.stage.value;
          final pct = (p * 100).round();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analyzing your resume…', style: AppText.bodyBold),
              const SizedBox(height: 6),
              Text(st, style: AppText.muted),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: p.clamp(0.0, 1.0),
                  minHeight: 10,
                  color: AppColors.primary,
                  backgroundColor: AppColors.border,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text('$pct%', style: AppText.muted),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Empty state before result
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.uploaded, required this.onAnalyze});
  final bool uploaded;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          const Icon(Icons.analytics_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              uploaded
                  ? 'Ready to analyze. Press “Analyze now”.'
                  : 'Upload a resume to run analysis.',
              style: AppText.body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary (score ring + grade + chips)
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value!;

    final atsPct = (res.atsScore / 100).clamp(0.0, 1.0);

    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            _ScoreDonut(
                label: 'Overall', value: res.score, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _GradeChip(grade: res.grade),
                  _InfoChip(
                      icon: Icons.find_in_page_outlined,
                      label: 'Words',
                      value: '${res.wordCount}'),
                  _InfoChip(
                      icon: Icons.picture_as_pdf_outlined,
                      label: 'Pages',
                      value: '${res.pageCount}'),
                  _MiniDonut(
                      label: 'ATS', pct: atsPct, text: '${res.atsScore}%'),
                  _InfoChip(
                      icon: Icons.key_outlined,
                      label: 'Keywords',
                      value:
                          '${controller.matchedKeywords}/${controller.totalKeywords}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreDonut extends StatelessWidget {
  const _ScoreDonut(
      {required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = (value / 100).clamp(0.0, 1.0);
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
                value: 1,
                strokeWidth: 12,
                valueColor: const AlwaysStoppedAnimation(Color(0xFFF3F4F6))),
          ),
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
                value: pct,
                strokeWidth: 12,
                valueColor: AlwaysStoppedAnimation(color),
                backgroundColor: Colors.transparent),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${value.toInt()}%',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 18)),
              Text(label, style: AppText.muted),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniDonut extends StatelessWidget {
  const _MiniDonut(
      {required this.label, required this.pct, required this.text});
  final String label;
  final double pct;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              strokeWidth: 6,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13)),
              Text(label, style: AppText.muted.copyWith(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip({required this.grade});
  final String grade;

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (grade) {
      case 'A':
        c = const Color(0xFF16A34A);
        break;
      case 'B':
        c = const Color(0xFF10B981);
        break;
      case 'C':
        c = const Color(0xFFF59E0B);
        break;
      default:
        c = const Color(0xFFEF4444);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium_rounded, size: 16),
          const SizedBox(width: 6),
          Text('Grade $grade',
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text('$label: ', style: AppText.bodyBold.copyWith(fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Section scores (horizontal bars)
class _SectionScoresCard extends StatelessWidget {
  const _SectionScoresCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value!;
    final entries = res.sectionScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Section scores', style: AppText.bodyBold),
            const SizedBox(height: 12),
            ...entries.map((e) => _BarRow(label: e.key, value: e.value / 100)),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: AppText.muted)),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 10,
                color: AppColors.primary,
                backgroundColor: AppColors.border,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
              width: 40,
              child: Text('$pct%',
                  textAlign: TextAlign.right, style: AppText.bodyBold)),
        ],
      ),
    );
  }
}

/// ATS checks
class _AtsChecksCard extends StatelessWidget {
  const _AtsChecksCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value!;
    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ATS checks', style: AppText.bodyBold),
            const SizedBox(height: 8),
            ...res.atsChecks.map((a) => _AtsRow(check: a)),
          ],
        ),
      ),
    );
  }
}

class _AtsRow extends StatelessWidget {
  const _AtsRow({required this.check});
  final AtsCheck check;

  @override
  Widget build(BuildContext context) {
    final ok = check.pass;
    final color = ok ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ok ? const Color(0xFFE9F9EF) : const Color(0xFFFFEFEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: color),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(check.name, style: AppText.bodyBold),
              const SizedBox(height: 2),
              Text(check.note, style: AppText.muted),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Keywords
class _KeywordsCard extends StatelessWidget {
  const _KeywordsCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value!;
    final kws = res.keywords;
    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Keywords match', style: AppText.bodyBold),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kws
                  .map((k) => _KeywordPill(text: k.keyword, freq: k.frequency))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeywordPill extends StatelessWidget {
  const _KeywordPill({required this.text, required this.freq});
  final String text;
  final int freq;

  @override
  Widget build(BuildContext context) {
    final matched = freq > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: matched ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: matched ? const Color(0xFF3B82F6) : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
              matched
                  ? Icons.verified_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 16,
              color: matched ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(text,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          if (matched) ...[
            const SizedBox(width: 6),
            Text('×$freq', style: AppText.muted.copyWith(fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

/// Suggestions
class _SuggestionsCard extends StatelessWidget {
  const _SuggestionsCard({required this.controller});
  final ResumeAnalysisController controller;

  @override
  Widget build(BuildContext context) {
    final res = controller.result.value!;
    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Suggestions', style: AppText.bodyBold),
            const SizedBox(height: 10),
            ...res.suggestions.map((s) => _SuggestionTile(s: s)),
            const SizedBox(height: 12),
            if (res.strengths.isNotEmpty || res.risks.isNotEmpty) ...[
              Text('Highlights', style: AppText.bodyBold),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...res.strengths.map(
                      (t) => _Badge(text: t, color: const Color(0xFF16A34A))),
                  ...res.risks.map(
                      (t) => _Badge(text: t, color: const Color(0xFFF59E0B))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.s});
  final Suggestion s;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _colors();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withValues(alpha: 0.25))),
      child: Row(
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title, style: AppText.bodyBold),
              const SizedBox(height: 2),
              Text(s.detail, style: AppText.body),
            ]),
          ),
        ],
      ),
    );
  }

  (Color bg, Color fg, IconData icon) _colors() {
    switch (s.severity) {
      case SuggestionSeverity.high:
        return (
          const Color(0xFFFFEFEE),
          const Color(0xFFEF4444),
          Icons.priority_high_rounded
        );
      case SuggestionSeverity.medium:
        return (
          const Color(0xFFFFF7ED),
          const Color(0xFFF59E0B),
          Icons.tips_and_updates_outlined
        );
      case SuggestionSeverity.low:
        return (
          const Color(0xFFEFF6FF),
          const Color(0xFF3B82F6),
          Icons.lightbulb_outline
        );
      case SuggestionSeverity.info:
        return (
          const Color(0xFFF3F4F6),
          AppColors.textSecondary,
          Icons.info_outline
        );
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
