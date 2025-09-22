// interview_preparation_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/interview_prep_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/data/interview_api.dart';
import '../../helper_functions/shape_backdrop.dart';
import '../../helper_functions/snackbar_helper.dart';

class InterviewPreparationScreen extends StatelessWidget {
  InterviewPreparationScreen({super.key});

  final InterviewPrepController c = Get.put(InterviewPrepController());

  @override
  Widget build(BuildContext context) {
    const headerH = 270.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => c.fetchAll(),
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
                        offset: Offset(0, 6))
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ShapeBackdrop(seed: 404),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Left block: title + role + chips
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
                                      const Text('Interview preparation',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800)),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Role selector
                                  Obx(() {
                                    final selected = c.roleKey.value;
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Color(0x22000000),
                                              blurRadius: 10,
                                              offset: Offset(0, 4))
                                        ],
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: selected,
                                          isExpanded: true,
                                          hint: const Text(
                                            'Select your target role',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600),
                                          ),
                                          icon: const Icon(
                                              Icons.expand_more_rounded),
                                          items: [
                                            const DropdownMenuItem(
                                                value: null,
                                                child: Text('All roles')),
                                            ...c.roles.map(
                                              (r) => DropdownMenuItem(
                                                value: r['key']!,
                                                child: Text(r['label']!,
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ),
                                            ),
                                          ],
                                          onChanged: (v) {
                                            c.setRole(v);
                                          },
                                        ),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: const [
                                      _HeaderChip('7-day plan'),
                                      _HeaderChip('Curated resources'),
                                      _HeaderChip('Practice questions'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Right: action
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey
                                        .shade200, // background circle color
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    onPressed: () => c.resetProgress(),
                                    icon: const Icon(Icons.replay_rounded),
                                    color: AppColors.primary,
                                    tooltip: "Reset Progress",
                                  ),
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

            // ── Filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Search
                        Expanded(
                          child: TextField(
                            onChanged: c.setQuery,
                            decoration: InputDecoration(
                              hintText:
                                  'Search by title, summary, source, or question…',
                              prefixIcon: const Icon(Icons.search_rounded),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: AppColors.border),
                              ),
                              fillColor: Colors.white,
                              filled: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _FilterPopup(controller: c),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Active filters line
                    Obx(() {
                      final hasActive = c.query.value.trim().isNotEmpty ||
                          c.diffFilter.isNotEmpty ||
                          c.topicFilter.isNotEmpty ||
                          c.roleKey.value != null;
                      if (!hasActive) return const SizedBox.shrink();
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: -6,
                          children: [
                            if (c.roleKey.value != null)
                              _ActiveBadge(
                                text: c.roles.firstWhereOrNull((e) =>
                                        e['key'] ==
                                        c.roleKey.value)?['label'] ??
                                    'Role',
                                onClear: () => c.setRole(null),
                              ),
                            if (c.query.value.trim().isNotEmpty)
                              _ActiveBadge(
                                text: '“${c.query.value.trim()}”',
                                onClear: () => c.setQuery(''),
                              ),
                            ...c.diffFilter.map(
                              (d) => _ActiveBadge(
                                text: difficultyLabel(d),
                                onClear: () => c.toggleDifficulty(d),
                              ),
                            ),
                            ...c.topicFilter.map(
                              (t) => _ActiveBadge(
                                text: c.topics
                                        .firstWhereOrNull((x) => x.id == t)
                                        ?.title ??
                                    t,
                                onClear: () => c.toggleTopic(t),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: c.clearFilters,
                              icon: const Icon(Icons.filter_alt_off_rounded),
                              label: const Text('Clear'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ── Weekly plan
            SliverToBoxAdapter(
              child: _PlanStrip(controller: c),
            ),

            // ── Resources
            SliverToBoxAdapter(
              child: _SectionHeader(
                icon: Icons.menu_book_rounded,
                title: 'Curated resources',
                action: Obx(() => Text(
                      '${c.filteredResources().length} items',
                      style: AppText.muted,
                    )),
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                if (c.isLoading.value) return const _ResourceSkeleton();
                final items = c.filteredResources();
                if (items.isEmpty) {
                  return const _EmptyCard(
                      text:
                          'No resources match your filters. Try widening your search.');
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    children: items
                        .map((r) => _ResourceCard(controller: c, res: r))
                        .toList(),
                  ),
                );
              }),
            ),

            // ── Tips
            SliverToBoxAdapter(
              child: _SectionHeader(
                icon: Icons.tips_and_updates_rounded,
                title: 'Quick tips',
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                final items = c.filteredTips();
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: _EmptyCard(text: 'No tips for your filters yet.'),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                  child: Column(
                    children: items.map((t) => _TipTile(t: t)).toList(),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Header bits & sections
// ─────────────────────────────────────────────────────────────────────────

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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.action,
  });

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const Spacer(),
          if (action != null) action!,
        ],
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
        side: BorderSide(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
      ),
    );
  }
}

class _FilterPopup extends StatelessWidget {
  const _FilterPopup({required this.controller});
  final InterviewPrepController controller;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Filters',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * .78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Difficulty',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Obx(() => Wrap(
                      spacing: 6,
                      children: PrepDifficulty.values.map((d) {
                        final selected = controller.diffFilter.contains(d);
                        return FilterChip(
                          label: Text(difficultyLabel(d)),
                          selected: selected,
                          onSelected: (_) => controller.toggleDifficulty(d),
                        );
                      }).toList(),
                    )),
                const SizedBox(height: 12),
                const Text('Topics',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Obx(() => Wrap(
                      spacing: 6,
                      children: controller.topics.map((t) {
                        final selected = controller.topicFilter.contains(t.id);
                        return FilterChip(
                          label: Text(t.title),
                          selected: selected,
                          onSelected: (_) => controller.toggleTopic(t.id),
                        );
                      }).toList(),
                    )),
              ],
            ),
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

// ─────────────────────────────────────────────────────────────────────────
// Weekly plan strip
// ─────────────────────────────────────────────────────────────────────────
class _PlanStrip extends StatelessWidget {
  const _PlanStrip({required this.controller});
  final InterviewPrepController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plan = controller.weeklyPlan;
      if (plan.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 136,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          scrollDirection: Axis.horizontal,
          itemCount: plan.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final p = plan[i];
            return Container(
              width: 220,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Day ${p.day}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(p.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body),
                  const Spacer(),
                  Row(
                    children: [
                      _TinyBadge(
                          icon: Icons.menu_book_outlined,
                          label: '${p.resourceIds.length}'),
                      const SizedBox(width: 8),
                      _TinyBadge(
                          icon: Icons.quiz_outlined,
                          label: '${p.questionIds.length}'),
                      const Spacer(),
                      Text('${p.estimateMin}m', style: AppText.muted),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({required this.icon, required this.label});
  final IconData icon;
  final String label;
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
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Resources
// ─────────────────────────────────────────────────────────────────────────
class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.controller, required this.res});
  final InterviewPrepController controller;
  final PrepResource res;

  @override
  Widget build(BuildContext context) {
    final isVideo = res.type == ResourceType.video;
    final isArticle = res.type == ResourceType.article;
    final color = isVideo
        ? const Color(0xFFEFF6FF)
        : isArticle
            ? const Color(0xFFE9F9EF)
            : const Color(0xFFFFF7ED);

    final icon = isVideo
        ? Icons.play_circle_outline
        : isArticle
            ? Icons.article_outlined
            : Icons.checklist_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          // Body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // title + actions
                Row(
                  children: [
                    Expanded(
                      child: Text(res.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    Obx(() {
                      final booked =
                          controller.bookmarkedResourceIds.contains(res.id);
                      return IconButton(
                        tooltip: booked ? 'Bookmarked' : 'Bookmark',
                        onPressed: () =>
                            controller.toggleBookmarkResource(res.id),
                        icon: Icon(
                          booked ? Icons.bookmark : Icons.bookmark_border,
                          color: AppColors.primary,
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 4),
                Text(res.summary, maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _ChipBadge(
                      label: resourceTypeLabel(res.type),
                      icon: icon,
                    ),
                    _ChipBadge(
                      label: '${res.durationMin}m',
                      icon: Icons.schedule_rounded,
                    ),
                    _ChipBadge(
                      label: difficultyLabel(res.difficulty),
                      color: _diffColor(res.difficulty),
                    ),
                    _ChipBadge(
                      label: res.source,
                      icon: Icons.link_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _openUrl(res.url),
                      icon: const Icon(
                        Icons.open_in_new_rounded,
                        color: Colors.white,
                      ),
                      label: const Text('Open'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() {
                      final done = controller.doneResourceIds.contains(res.id);
                      return OutlinedButton.icon(
                        onPressed: done
                            ? null
                            : () => controller.markResourceDone(res.id),
                        icon: Icon(
                          done
                              ? Icons.check_circle_rounded
                              : Icons.task_alt_rounded,
                        ),
                        label: Text(done ? 'Completed' : 'Mark done'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              done ? AppColors.success : AppColors.primary,
                          side: BorderSide(
                              color:
                                  done ? AppColors.success : AppColors.primary),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _diffColor(PrepDifficulty d) {
    switch (d) {
      case PrepDifficulty.easy:
        return const Color(0xFF16A34A);
      case PrepDifficulty.medium:
        return const Color(0xFFF59E0B);
      case PrepDifficulty.hard:
        return const Color(0xFFEF4444);
    }
  }

  Future<void> _openUrl(String courseurl) async {
    final Uri url = Uri.parse(courseurl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}

class _ResourceSkeleton extends StatelessWidget {
  const _ResourceSkeleton();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: List.generate(
          3,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 98,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Tips
// ─────────────────────────────────────────────────────────────────────────
class _TipTile extends StatelessWidget {
  const _TipTile({required this.t});
  final PrepTip t;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(t.text, style: AppText.body)),
          if (t.link != null)
            TextButton.icon(
              onPressed: () async {
                final ok = await canLaunchUrl(Uri.parse(t.link!));
                if (ok) {
                  await launchUrl(Uri.parse(t.link!),
                      mode: LaunchMode.externalApplication);
                } else {
                  SnackbarHelper.error(
                      'Link error', 'Could not open ${t.link}');
                }
              },
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Open'),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Shared bits
// ─────────────────────────────────────────────────────────────────────────
class _ChipBadge extends StatelessWidget {
  const _ChipBadge({required this.label, this.icon, this.color});
  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.black87;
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
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 6, 0, 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}
