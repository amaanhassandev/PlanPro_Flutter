import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/career_roadmap_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';
import '../../helper_functions/snackbar_helper.dart';

class CareerRoadmapScreen extends StatelessWidget {
  CareerRoadmapScreen({super.key});

  final CareerRoadmapController c = Get.put(CareerRoadmapController());
  final _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 350));
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _Header(controller: c)),
            SliverToBoxAdapter(child: _Filters(controller: c)),
            SliverToBoxAdapter(child: _Tracks(controller: c)),
            SliverToBoxAdapter(child: _TrackMeta(controller: c)),

            // ✅ Steps list now has its own Obx to react to track/filter changes
            SliverToBoxAdapter(
              child: Obx(() {
                // establish dependencies for rebuild
                final _ = [
                  c.selectedCareer.value?.id,
                  c.selectedTrackIndex.value,
                  c.query.value,
                  c.diffFilter.length,
                  c.typeFilter.length,
                  c.showOnlyUndone.value,
                ];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: _StepsList(controller: c),
                );
              }),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      // Sticky footer actions for current track
      bottomNavigationBar: _FooterBar(controller: c),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Header (gradient, career selector, progress ring)
/// ─────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    final h = 320.0;

    return Container(
      height: h,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF3D8BFF)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, 6))
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ShapeBackdrop(seed: 88),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Obx(() {
                final career = controller.selectedCareer.value;
                final progress =
                    controller.selectedCareerProgress.clamp(0.0, 1.0);
                final totalHours = controller.selectedCareerTotalHours;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Left: back + title + selector
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top row
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Get.back(),
                                icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white),
                              ),
                              const SizedBox(width: 6),
                              const Text('Career roadmap',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Selector
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 0),
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x22000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4))
                              ],
                            ),
                            child: Obx(() => DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: career?.id,
                                    isExpanded: true,
                                    icon: const Icon(Icons.expand_more_rounded),
                                    style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600),
                                    items: controller.careers.map((cr) {
                                      return DropdownMenuItem(
                                        value: cr.id,
                                        child: Text(cr.title,
                                            overflow: TextOverflow.ellipsis),
                                      );
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        controller.selectCareerById(v);
                                      }
                                    },
                                  ),
                                )),
                          ),
                          const SizedBox(height: 10),

                          // Summary text
                          if (career != null)
                            Text(
                              career.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.3),
                            ),
                          const SizedBox(height: 5),
                          if (career != null)
                            Wrap(
                              spacing: 6,
                              runSpacing: -2,
                              children: [
                                for (final s in career.skills.take(3))
                                  _SummaryChip(text: s),
                                if (career.skills.length > 3)
                                  _SummaryChip(
                                      text:
                                          '+${career.skills.length - 3} more'),
                              ],
                            ),
                        ],
                      ),
                    ),

                    // Right: progress ring
                    SizedBox(
                      width: 120,
                      height: 120,
                      child:
                          _ProgressRing(progress: progress, hours: totalHours),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.progress, required this.hours});
  final double progress;
  final int hours;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, val, __) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: 1,
                strokeWidth: 10,
                valueColor: const AlwaysStoppedAnimation(Color(0x22FFFFFF)),
              ),
            ),
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: val.clamp(0.0, 1.0),
                strokeWidth: 10,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
                backgroundColor: Colors.transparent,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$pct%',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                Text('$hours h',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Filters: search + chips (difficulty, type, undone)
/// ─────────────────────────────────────────────────────────────────────────
class _Filters extends StatelessWidget {
  const _Filters({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        children: [
          // Search
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => controller.query.value = v,
                  decoration: InputDecoration(
                    hintText: 'Search steps, skills, tools...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _FilterPopup(controller: controller),
            ],
          ),
          const SizedBox(height: 8),
          // Active filters line (optional)
          Obx(() {
            final filtersActive = controller.diffFilter.isNotEmpty ||
                controller.typeFilter.isNotEmpty ||
                controller.showOnlyUndone.value;
            if (!filtersActive) return const SizedBox.shrink();
            return Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: -8,
                children: [
                  if (controller.showOnlyUndone.value)
                    _ActiveBadge(
                        text: 'Only undone',
                        onClear: () => controller.showOnlyUndone.value = false),
                  ...controller.diffFilter.map((d) => _ActiveBadge(
                        text: difficultyLabel(d),
                        onClear: () => controller.diffFilter.remove(d),
                      )),
                  ...controller.typeFilter.map((t) => _ActiveBadge(
                        text: stepTypeLabel(t),
                        onClear: () => controller.typeFilter.remove(t),
                      )),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterPopup extends StatelessWidget {
  const _FilterPopup({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Filters',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Difficulty',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Obx(() => Wrap(
                    spacing: 6,
                    children: Difficulty.values.map((d) {
                      final selected = controller.diffFilter.contains(d);
                      return FilterChip(
                        label: Text(difficultyLabel(d)),
                        selected: selected,
                        onSelected: (_) {
                          if (selected) {
                            controller.diffFilter.remove(d);
                          } else {
                            controller.diffFilter.add(d);
                          }
                        },
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 12),
              const Text('Step type',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Obx(() => Wrap(
                    spacing: 6,
                    children: StepType.values.map((t) {
                      final selected = controller.typeFilter.contains(t);
                      return FilterChip(
                        label: Text(stepTypeLabel(t)),
                        selected: selected,
                        onSelected: (_) {
                          if (selected) {
                            controller.typeFilter.remove(t);
                          } else {
                            controller.typeFilter.add(t);
                          }
                        },
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 12),
              Obx(() => SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Only undone'),
                    value: controller.showOnlyUndone.value,
                    onChanged: (v) => controller.showOnlyUndone.value = v,
                  )),
            ],
          ),
        ),
      ],
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.tune_rounded, color: AppColors.primary),
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.text, required this.onClear});
  final String text;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text),
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      onDeleted: onClear,
      backgroundColor: const Color(0xFFEFF6FF),
      shape: StadiumBorder(
          side:
              BorderSide(color: const Color(0xFF3B82F6).withValues(alpha: .4))),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Track selector (pills) + subtitle and next step card
/// ─────────────────────────────────────────────────────────────────────────
class _Tracks extends StatelessWidget {
  const _Tracks({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final career = controller.selectedCareer.value;
      if (career == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(left: 16, top: 6, right: 16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(career.tracks.length, (i) {
              final t = career.tracks[i];
              final active = controller.selectedTrackIndex.value == i;
              return Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                child: _TrackPill(
                  title: t.title,
                  progress: t.progress,
                  active: active,
                  onTap: () => controller.selectTrack(i),
                ),
              );
            }),
          ),
        ),
      );
    });
  }
}

class _TrackPill extends StatelessWidget {
  const _TrackPill(
      {required this.title,
      required this.progress,
      required this.active,
      required this.onTap});
  final String title;
  final double progress;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: active ? const Color(0xFF3B82F6) : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color:
                    active ? const Color(0xFF3B82F6) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('$pct%',
                  style: TextStyle(
                      color: active ? Colors.white : Colors.black87,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackMeta extends StatelessWidget {
  const _TrackMeta({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final career = controller.selectedCareer.value;
      final track = controller.currentTrack;
      final next = controller.nextSuggestedStep;
      if (career == null || track == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(track.subtitle, style: AppText.body),
            const SizedBox(height: 10),
            if (next != null)
              _NextStepCard(
                title: 'Next suggested step',
                stepTitle: next.title,
                onJump: () {
                  // Scroll to steps area; (could add jump-to specific index logic)
                },
              ),
          ],
        ),
      );
    });
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard(
      {required this.title, required this.stepTitle, required this.onJump});
  final String title;
  final String stepTitle;
  final VoidCallback onJump;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.rocket_launch_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(stepTitle, style: AppText.body),
              ],
            ),
          ),
          TextButton(onPressed: onJump, child: const Text('Jump')),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Steps list for current track
/// ─────────────────────────────────────────────────────────────────────────
class _StepsList extends StatelessWidget {
  const _StepsList({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    final track = controller.currentTrack;
    final career = controller.selectedCareer.value;
    if (track == null || career == null) {
      return const SizedBox.shrink();
    }

    // Apply step filters
    final filtered = controller.applyStepFilters(track.steps).where((s) {
      final q = controller.query.value.trim().toLowerCase();
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
    }).toList();

    if (filtered.isEmpty) {
      return Container(
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text('Nothing to show. Try clearing filters.'),
      );
    }

    return Column(
      children: List.generate(filtered.length, (i) {
        final step = filtered[i];
        final index = track.steps.indexOf(step);
        return _StepCard(
          idx: index + 1,
          careerId: career.id,
          trackId: track.id,
          step: step,
          onToggle: () =>
              controller.toggleStepDone(career.id, track.id, step.id),
        );
      }),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.idx,
    required this.careerId,
    required this.trackId,
    required this.step,
    required this.onToggle,
  });

  final int idx;
  final String careerId;
  final String trackId;
  final RoadmapStep step;
  final VoidCallback onToggle;

  Color _diffColor(Difficulty d) {
    switch (d) {
      case Difficulty.beginner:
        return const Color(0xFF16A34A);
      case Difficulty.intermediate:
        return const Color(0xFFF59E0B);
      case Difficulty.advanced:
        return const Color(0xFFEF4444);
      case Difficulty.expert:
        return const Color(0xFFEF3344);
    }
  }

  IconData _typeIcon(StepType t) {
    switch (t) {
      case StepType.core:
        return Icons.star_border_rounded;
      case StepType.optional:
        return Icons.extension_rounded;
      case StepType.project:
        return Icons.home_repair_service_rounded;
      case StepType.certification:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Index marker
          Container(
            height: 36,
            width: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFF3B82F6).withValues(alpha: .3)),
            ),
            child: Text('$idx',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: Color(0xFF1F6FEB))),
          ),
          const SizedBox(width: 12),

          // Body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // title + done
                Row(
                  children: [
                    Expanded(
                      child: Text(step.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    Obx(() => IconButton(
                          tooltip: step.done.value
                              ? 'Mark as undone'
                              : 'Mark as done',
                          onPressed: onToggle,
                          icon: Icon(
                            step.done.value
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: step.done.value
                                ? const Color(0xFF16A34A)
                                : AppColors.primary,
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 4),
                Text(step.description, style: AppText.body),

                const SizedBox(height: 8),
                // badges
                Wrap(
                  spacing: 8,
                  runSpacing: -4,
                  children: [
                    _Badge(
                        label: stepTypeLabel(step.type),
                        icon: _typeIcon(step.type)),
                    _Badge(
                        label: difficultyLabel(step.difficulty),
                        color: _diffColor(step.difficulty)),
                    _Badge(
                        label: '${step.estimatedHours}h',
                        icon: Icons.schedule_rounded),
                    if (step.prerequisites.isNotEmpty)
                      _Badge(
                          label: 'Prereqs: ${step.prerequisites.length}',
                          icon: Icons.link_rounded),
                  ],
                ),

                // resources
                if (step.resources.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: step.resources.map((r) {
                      return OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999)),
                        ),
                        icon:
                            Icon(r.icon ?? Icons.open_in_new_rounded, size: 16),
                        label: Text(r.title, overflow: TextOverflow.ellipsis),
                        onPressed: () => _openUrl(r.url),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openUrl(courseurl) async {
    final Uri url = Uri.parse(courseurl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.icon, this.color});
  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color ?? AppColors.primary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color ?? Colors.black87),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Footer bar
/// ─────────────────────────────────────────────────────────────────────────
class _FooterBar extends StatelessWidget {
  const _FooterBar({required this.controller});
  final CareerRoadmapController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final career = controller.selectedCareer.value;
      final track = controller.currentTrack;
      if (career == null || track == null) return const SizedBox.shrink();

      final pct = (track.progress * 100).round();
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.resetCareerProgress(career.id),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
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
                  onPressed: () {
                    final career = controller.selectedCareer.value;
                    final track = controller.currentTrack;
                    if (career == null || track == null) return;

                    controller.markTrackComplete(career.id, track.id);

                    final idx = controller.selectedTrackIndex.value;
                    final total = career.tracks.length;

                    if (idx < total - 1) {
                      controller.selectTrack(idx + 1); // move to next track
                    } else {
                      SnackbarHelper.success(
                          'Roadmap completed', 'You have finished all tracks!');
                    }
                  },
                  icon: const Icon(Icons.done_all_rounded),
                  label: Text('Complete track ($pct%)'),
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
    });
  }
}
