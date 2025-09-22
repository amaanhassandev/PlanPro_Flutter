// lib/screens/skills/skill_courses_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/skill_courses_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';
import '../../helper_functions/snackbar_helper.dart';

class SkillCoursesScreen extends StatelessWidget {
  SkillCoursesScreen({super.key});

  final SkillCoursesController c = Get.put(SkillCoursesController());
  final _savedOnly = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Obx(() {
        final loading = c.isLoading.value;
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => c.refreshCourses(),
          child: CustomScrollView(
            controller: c.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                  child: _Header(controller: c, savedOnly: _savedOnly)),
              SliverToBoxAdapter(child: _FiltersBar(controller: c)),

              // List content as SliverList (builder)
              Obx(() {
                List<Course> list = c.visible;
                if (_savedOnly.value) {
                  list = list.where((e) => c.isBookmarked(e.id)).toList();
                }

                if (loading) {
                  return SliverToBoxAdapter(
                    child: Column(
                      children: List.generate(6, (_) => const _SkeletonCard())
                          .toList(),
                    ),
                  );
                }
                if (c.error.value != null) {
                  return SliverToBoxAdapter(
                    child: _ErrorState(
                        message: c.error.value!, onRetry: c.fetchFirstPage),
                  );
                }
                if (list.isEmpty) {
                  return const SliverToBoxAdapter(child: _EmptyState());
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      if (i < list.length) {
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom: i == list.length - 1 ? 0 : 12),
                          child: _CourseCard(course: list[i], controller: c),
                        );
                      }
                      // bottom loader row
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Obx(() => c.isLoadingMore.value
                              ? const CircularProgressIndicator()
                              : const SizedBox.shrink()),
                        ),
                      );
                    },
                    childCount: list.length + 1, // +1 for bottom loader slot
                  ),
                );
              }),
              // small safe area padding
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFiltersSheet(Get.context!, c),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.tune_rounded),
        label: const Text('Filters'),
      ),
    );
  }

  void _openFiltersSheet(BuildContext context, SkillCoursesController c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _FiltersSheet(controller: c, savedOnly: _savedOnly),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Header with gradient, search & saved toggle
/// ─────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.controller, required this.savedOnly});
  final SkillCoursesController controller;
  final RxBool savedOnly;

  @override
  Widget build(BuildContext context) {
    final h = 230.0;
    return Container(
      height: h,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, Color(0xFF3D8BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 6))
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ShapeBackdrop(seed: 333),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // top row
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      const Text('Skill Boost Courses',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Obx(() {
                        final on = savedOnly.value;
                        return IconButton(
                          tooltip:
                              on ? 'Showing saved only' : 'Show saved only',
                          onPressed: () => savedOnly.value = !on,
                          icon: Icon(
                            on
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: Colors.white,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // search
                  TextField(
                    onChanged: controller.setQuery,
                    decoration: InputDecoration(
                      hintText: 'Search courses, skills, platforms…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // quick chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(() {
                      // take top 12 skills for quick chips
                      final quick = controller.skills.take(12).toList();
                      return Row(
                        children: quick.map((s) {
                          final active = controller.selectedSkill.value == s;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: active,
                              onSelected: (_) =>
                                  controller.setSkill(active ? null : s),
                              selectedColor: AppColors.primarySoft,
                              labelStyle: TextStyle(
                                color:
                                    active ? AppColors.primary : Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                              shape: StadiumBorder(
                                side: BorderSide(
                                    color: active
                                        ? AppColors.primary
                                        : AppColors.border),
                              ),
                              backgroundColor: Colors.white,
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// small horizontal info bar under header
class _FiltersBar extends StatelessWidget {
  const _FiltersBar({required this.controller});
  final SkillCoursesController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filters = <Widget>[];

      if (controller.selectedPlatform.value != null) {
        filters.add(_FilterChipText(
          text: controller.selectedPlatform.value!,
          onClear: () => controller.setPlatform(null),
        ));
      }
      if (controller.selectedLevel.value != null) {
        filters.add(_FilterChipText(
          text: courseLevelLabel(controller.selectedLevel.value!),
          onClear: () => controller.setLevel(null),
        ));
      }
      if (controller.minRating.value > 0) {
        filters.add(_FilterChipText(
          text: 'Rating ${controller.minRating.value.toStringAsFixed(1)}+',
          onClear: () => controller.setMinRating(0),
        ));
      }
      if (controller.onlyFree.value) {
        filters.add(_FilterChipText(
          text: 'Free only',
          onClear: () => controller.setOnlyFree(false),
        ));
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: -6,
                children: filters.isEmpty
                    ? [
                        Text('Tip: use the Filters button to refine results',
                            style: AppText.muted)
                      ]
                    : filters,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<CourseSortBy>(
              tooltip: 'Sort',
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: controller.setSort,
              itemBuilder: (_) => CourseSortBy.values
                  .map((s) => PopupMenuItem(
                        value: s,
                        child: Text(_sortLabel(s)),
                      ))
                  .toList(),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sort_rounded, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Obx(() => Text(
                          _sortLabel(controller.sortBy.value),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  String _sortLabel(CourseSortBy s) {
    switch (s) {
      case CourseSortBy.relevance:
        return 'Relevance';
      case CourseSortBy.rating:
        return 'Top rated';
      case CourseSortBy.newest:
        return 'Newest';
      case CourseSortBy.duration:
        return 'Shortest';
      case CourseSortBy.popularity:
        return 'Popular';
    }
  }
}

class _FilterChipText extends StatelessWidget {
  const _FilterChipText({required this.text, required this.onClear});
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
          side: BorderSide(color: const Color(0xFF3B82F6).withOpacity(.35))),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Course card
/// ─────────────────────────────────────────────────────────────────────────
class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.controller});
  final Course course;
  final SkillCoursesController controller;

  @override
  Widget build(BuildContext context) {
    final isFree = course.priceType == CoursePriceType.free;

    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => controller.openCourse(course.url),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // thumbnail
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child:
                    const Icon(Icons.school_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              // body
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // title + bookmark
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(course.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                        ),
                        const SizedBox(width: 8),
                        Obx(() {
                          final saved = controller.isBookmarked(course.id);
                          return IconButton(
                            tooltip: saved ? 'Saved' : 'Save',
                            onPressed: () =>
                                controller.toggleBookmark(course.id),
                            icon: Icon(
                                saved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color:
                                    saved ? AppColors.primary : Colors.black45),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // platform + skill line
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Badge(icon: Icons.public, text: course.platform),
                        _Badge(
                            icon: Icons.category_rounded, text: course.skill),
                      ],
                    ),

                    const SizedBox(height: 8),
                    // stars + level + duration + price
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _StarRow(rating: course.rating),
                        _Dot(),
                        Text(courseLevelLabel(course.level),
                            style: AppText.bodySmall),
                        _Dot(),
                        Text('${course.durationHrs}h',
                            style: AppText.bodySmall),
                        _Dot(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isFree
                                ? AppColors.successBg
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: isFree
                                    ? AppColors.success
                                    : AppColors.primary),
                          ),
                          child: Text(isFree ? 'Free' : 'Paid',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: isFree
                                    ? AppColors.success
                                    : AppColors.primary,
                              )),
                        ),
                      ],
                    ),
                    if (course.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: -6,
                        children:
                            course.tags.map((t) => _TagChip(text: t)).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => controller.openCourse(course.url),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Open'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton.icon(
                          onPressed: () {
                            controller.toggleBookmark(course.id);
                          },
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: const Text('Save'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});
  final IconData icon;
  final String text;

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
          const SizedBox(width: 6),
          Text(text, style: AppText.bodySmall),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      backgroundColor: const Color(0xFFF9FAFB),
      shape: StadiumBorder(side: BorderSide(color: AppColors.border)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});
  final double rating;

  @override
  Widget build(BuildContext context) {
    final full = rating.floor();
    final hasHalf = (rating - full) >= 0.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          IconData icon;
          if (i < full) {
            icon = Icons.star_rounded;
          } else if (i == full && hasHalf) {
            icon = Icons.star_half_rounded;
          } else {
            icon = Icons.star_border_rounded;
          }
          return Icon(icon, size: 16, color: const Color(0xFFFFC107));
        }),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: AppText.bodySmall),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
        width: 4,
        height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: const BoxDecoration(
            color: Color(0xFF9CA3AF), shape: BoxShape.circle));
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Filters Sheet
/// ─────────────────────────────────────────────────────────────────────────
class _FiltersSheet extends StatelessWidget {
  const _FiltersSheet({required this.controller, required this.savedOnly});
  final SkillCoursesController controller;
  final RxBool savedOnly;

  @override
  Widget build(BuildContext context) {
    final skills = ['(All)', ...controller.skills];
    final platforms = ['(All)', ...controller.platforms];

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scroll) {
        return SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                    height: 4,
                    width: 44,
                    decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(999))),
              ),
              const SizedBox(height: 12),
              const Text('Filters',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 14),

              // saved only
              Obx(() => SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show saved only'),
                    value: savedOnly.value,
                    onChanged: (v) => savedOnly.value = v,
                  )),
              const Divider(),

              // Skill
              const Text('Skill',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Obx(() {
                final sel = controller.selectedSkill.value ?? '(All)';
                return DropdownButtonFormField<String>(
                  value: sel,
                  isExpanded: true,
                  items: skills
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) =>
                      controller.setSkill(v == '(All)' ? null : v),
                  decoration: _ddDeco(),
                );
              }),
              const SizedBox(height: 12),

              // Platform
              const Text('Platform',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Obx(() {
                final sel = controller.selectedPlatform.value ?? '(All)';
                return DropdownButtonFormField<String>(
                  value: sel,
                  isExpanded: true,
                  items: platforms
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) =>
                      controller.setPlatform(v == '(All)' ? null : v),
                  decoration: _ddDeco(),
                );
              }),
              const SizedBox(height: 12),

              // Level
              const Text('Level',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Obx(() {
                final lv = controller.selectedLevel.value;
                return Wrap(
                  spacing: 8,
                  children: CourseLevel.values.map((l) {
                    final active = lv == l;
                    return ChoiceChip(
                      label: Text(courseLevelLabel(l)),
                      selected: active,
                      onSelected: (_) => controller.setLevel(active ? null : l),
                      selectedColor: AppColors.primarySoft,
                      labelStyle: TextStyle(
                        color: active ? AppColors.primary : Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: StadiumBorder(
                        side: BorderSide(
                            color:
                                active ? AppColors.primary : AppColors.border),
                      ),
                      backgroundColor: Colors.white,
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 12),

              // Min rating
              const Text('Minimum rating',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: controller.minRating.value,
                        min: 0,
                        max: 5,
                        divisions: 10,
                        label: controller.minRating.value.toStringAsFixed(1),
                        onChanged: controller.setMinRating,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(controller.minRating.value.toStringAsFixed(1),
                        style: AppText.bodyBold),
                  ],
                );
              }),
              const SizedBox(height: 6),

              // Free only
              Obx(() => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.onlyFree.value,
                    onChanged: (v) => controller.setOnlyFree(v ?? false),
                    title: const Text('Free courses only'),
                    controlAffinity: ListTileControlAffinity.leading,
                  )),

              const SizedBox(height: 10),
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        controller.clearFilters();
                        SnackbarHelper.info('Cleared', 'All filters cleared.');
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _ddDeco() => InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        filled: true,
        fillColor: Colors.white,
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// States
/// ─────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.travel_explore_rounded, color: AppColors.primary),
          const SizedBox(height: 10),
          Text('No courses match your filters.', style: AppText.body),
          const SizedBox(height: 6),
          Text('Try adjusting filters or search.', style: AppText.muted),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.danger),
          const SizedBox(height: 8),
          Text(message, style: AppText.body),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Skeleton card (simple placeholder without third-party packages)
/// ─────────────────────────────────────────────────────────────────────────
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    Widget box({double h = 16, double w = double.infinity}) => Container(
          height: h,
          width: w,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
        );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                box(w: double.infinity),
                const SizedBox(height: 8),
                box(w: double.infinity),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: box(w: 120, h: 12)),
                    const SizedBox(width: 8),
                    Expanded(child: box(w: 80, h: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
