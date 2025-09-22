// job_match_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../controller/job_match_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/snackbar_helper.dart';

class JobMatchScreen extends StatefulWidget {
  const JobMatchScreen({super.key});

  @override
  State<JobMatchScreen> createState() => _JobMatchScreenState();
}

class _JobMatchScreenState extends State<JobMatchScreen> {
  final JobMatchController c = Get.put(JobMatchController());
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >
        _scrollCtrl.position.maxScrollExtent - 400) {
      c.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    const headerH = 230.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        onRefresh: c.refreshJobs,
        color: AppColors.primary,
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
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
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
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
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Job matches',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Obx(() {
                              final ts = c.lastUpdated.value;
                              final label = ts == null
                                  ? '—'
                                  : DateFormat('MMM d, HH:mm')
                                      .format(ts.toLocal());
                              return Text(
                                'Updated $label',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Search & filters
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: c.setQuery,
                                decoration: InputDecoration(
                                  hintText: 'Search title, company, tag…',
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                        color: AppColors.border),
                                  ),
                                  suffixIcon: Obx(() {
                                    final hasQuery =
                                        c.query.value.trim().isNotEmpty;
                                    if (!hasQuery) return const SizedBox();
                                    return IconButton(
                                      tooltip: 'Clear',
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        c.setQuery('');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    );
                                  }),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _FilterButton(
                                controller: c, locationCtrl: _locationCtrl),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Role pills
                        SizedBox(
                          height: 36,
                          child: Obx(() {
                            final selected = c.roleKey.value;
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: c.suggestedRoles.length + 1,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                // First is "All"
                                if (i == 0) {
                                  final active = selected == null;
                                  return _RolePill(
                                    label: 'All',
                                    active: active,
                                    onTap: () => c.setRole(null),
                                  );
                                }
                                final item = c.suggestedRoles[i - 1];
                                final key = item['key']!;
                                final label = item['label']!;
                                final active = selected == key;
                                return _RolePill(
                                  label: label,
                                  active: active,
                                  onTap: () => c.setRole(key),
                                );
                              },
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Obx(() {
                  if (c.isLoading.value && c.jobs.isEmpty) {
                    return const _SkeletonList();
                  }
                  if (c.error.value != null) {
                    return _ErrorCard(
                      message: c.error.value!,
                      onRetry: () => c.fetchJobs(reset: true),
                    );
                  }
                  if (c.jobs.isEmpty) {
                    return _EmptyCard(onClear: c.clearAllFilters);
                  }
                  return const SizedBox.shrink();
                }),
              ),
            ),

            // Jobs list
            Obx(() {
              final list = c.jobs;
              if (list.isEmpty) {
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }
              return SliverList.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => Padding(
                  padding: EdgeInsets.fromLTRB(16, i == 0 ? 0 : 12, 16, 0),
                  child: _JobCard(job: list[i], controller: c),
                ),
              );
            }),

            // Load more / footer space
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Obx(() {
                  if (c.isLoadingMore.value) {
                    return const _LoadMoreBar(loading: true);
                  }
                  if (!c.hasMore.value) {
                    return const _LoadMoreBar(loading: false);
                  }
                  return const SizedBox.shrink();
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Widgets
/// ─────────────────────────────────────────────────────────────────────────
class _RolePill extends StatelessWidget {
  const _RolePill(
      {required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: active ? AppColors.primary : Colors.black87,
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.controller, required this.locationCtrl});
  final JobMatchController controller;
  final TextEditingController locationCtrl;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Filters',
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Location',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              TextField(
                controller: locationCtrl,
                onSubmitted: controller.setLocation,
                decoration: InputDecoration(
                  hintText: 'e.g., Karachi or Remote',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Type', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Obx(() => Wrap(
                    spacing: 6,
                    children: JobType.values.map((t) {
                      final selected = controller.typeFilter.contains(t);
                      return FilterChip(
                        label: Text(jobTypeLabel(t)),
                        selected: selected,
                        onSelected: (_) => controller.toggleType(t),
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 12),
              const Text('Work mode',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Obx(() => Wrap(
                    spacing: 6,
                    children: WorkMode.values.map((m) {
                      final selected = controller.modeFilter.contains(m);
                      return FilterChip(
                        label: Text(workModeLabel(m)),
                        selected: selected,
                        onSelected: (_) => controller.toggleMode(m),
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      locationCtrl.clear();
                      controller.clearAllFilters();
                      Navigator.pop(context);
                    },
                    child: const Text('Clear all'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      controller.setLocation(locationCtrl.text.trim());
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Apply'),
                  ),
                ],
              )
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
        child: const Icon(Icons.tune_rounded, color: Colors.black87),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.controller});
  final Job job;
  final JobMatchController controller;

  @override
  Widget build(BuildContext context) {
    final match = job.matchScore;
    final badgeColor = match >= 80
        ? AppColors.success
        : (match >= 65 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));

    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: logo + title/company + actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LogoBox(text: job.company),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(job.company, style: AppText.muted),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _Badge(
                              icon: Icons.location_on_outlined,
                              text: job.location),
                          if (job.salary.isNotEmpty)
                            _Badge(icon: Icons.attach_money, text: job.salary),
                          _Badge(
                              icon: Icons.work_outline,
                              text: jobTypeLabel(job.type)),
                          _Badge(
                              icon: Icons.public,
                              text: workModeLabel(job.mode)),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Obx(() {
                      final saved = controller.bookmarks.contains(job.id);
                      return IconButton(
                        tooltip: saved ? 'Saved' : 'Save',
                        onPressed: () => controller.toggleBookmark(job.id),
                        icon: Icon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                          color: saved ? AppColors.primary : Colors.black54,
                        ),
                      );
                    }),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: badgeColor.withOpacity(.5)),
                      ),
                      child: Text('$match%',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, color: badgeColor)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Tags
            Wrap(
              spacing: 8,
              runSpacing: -6,
              children: job.tags
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(t,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            // Description (clamped)
            Text(
              job.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppText.body,
            ),
            const SizedBox(height: 12),
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: job.description));
                      SnackbarHelper.success(
                          'Copied', 'Job description copied.');
                    },
                    icon: const Icon(Icons.copy_all_rounded),
                    label: const Text('Copy details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => controller.openLink(job.applyUrl),
                    icon: Icon(Icons.send_rounded, color: Colors.white),
                    label: Text('Apply now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Meta footer
            Row(
              children: [
                const Icon(Icons.travel_explore_outlined, size: 16),
                const SizedBox(width: 6),
                Text(job.source, style: AppText.muted),
                const Spacer(),
                Text(DateFormat('MMM d').format(job.createdAt),
                    style: AppText.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoBox extends StatelessWidget {
  const _LogoBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final initials = text.isEmpty
        ? '—'
        : text
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((e) => e[0])
            .join()
            .toUpperCase();
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(initials,
          style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 16)),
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
          const SizedBox(width: 4),
          Text(text,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _LoadMoreBar extends StatelessWidget {
  const _LoadMoreBar({required this.loading});
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary)),
          SizedBox(width: 10),
          Text('Loading more…'),
        ],
      );
    }
    return const Center(
        child: Text('You\'re all caught up',
            style: TextStyle(color: Colors.black54)));
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children:
          List.generate(4, (i) => const _SkeletonCard()).expand((w) sync* {
        yield w;
        yield const SizedBox(height: 12);
      }).toList(),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              _box(52, 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line(160),
                    const SizedBox(height: 8),
                    _line(100, .5),
                    const SizedBox(height: 10),
                    Row(children: [_chip(), const SizedBox(width: 6), _chip()]),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _box(60, 24),
            ],
          ),
          const Spacer(),
          _line(double.infinity, .7),
        ],
      ),
    );
  }

  Widget _box(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
      );

  Widget _line(double w, [double h = .8]) => _box(w, 12 * h);

  Widget _chip() => Container(
        height: 24,
        width: 78,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(999),
        ),
      );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, color: AppColors.primary),
          const SizedBox(height: 8),
          const Text('No jobs match your filters right now.',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Try broadening your filters or clearing them.',
              style: AppText.muted, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          TextButton(onPressed: onClear, child: const Text('Clear filters')),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444)),
          const SizedBox(height: 8),
          Text(message,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Colors.black87)),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          )
        ],
      ),
    );
  }
}
