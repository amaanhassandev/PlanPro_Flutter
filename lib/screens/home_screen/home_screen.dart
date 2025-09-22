import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plan_pro/screens/home_screen/notification_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/home_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';
import 'all_feature_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController c = Get.put(HomeController());
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgLight,
      drawer: _AppDrawer(controller: c),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: c.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header (gradient + shapes + rounded bottom)
            SliverToBoxAdapter(
                child: _Header(scaffoldKey: _scaffoldKey, controller: c)),

            // Quick Actions
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Quick actions',
                onViewAll: () {
                  Get.to(() => AllFeaturesScreen(controller: c));
                },
              ),
            ),
            _FeatureGrid(controller: c),

            // Daily Tips
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Daily tips',
                onViewAll: c.onViewAllTips,
              ),
            ),
            SliverToBoxAdapter(child: _TipsSection(controller: c)),

            // Recommended Courses
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Recommended courses',
                onViewAll: c.onViewAllCourses,
              ),
            ),
            SliverToBoxAdapter(child: _CoursesSection(controller: c)),

            // Jobs
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Jobs for you',
                onViewAll: c.onViewAllJobs,
              ),
            ),
            SliverToBoxAdapter(child: _JobsSection(controller: c)),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Header
/// ─────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.scaffoldKey, required this.controller});

  final GlobalKey<ScaffoldState> scaffoldKey;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final h = 220.0;

    return Container(
      height: h,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF3D8BFF)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ShapeBackdrop(seed: 47),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row: menu + notifications
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => scaffoldKey.currentState?.openDrawer(),
                        icon:
                            const Icon(Icons.menu_rounded, color: Colors.white),
                      ),
                      const Spacer(),
                      Obx(() {
                        final unread = controller.unreadNotifications.value;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              onPressed: () {
                                Get.to(NotificationScreen());
                              },
                              icon: const Icon(Icons.notifications_none_rounded,
                                  color: Colors.white),
                            ),
                            if (unread > 0)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text('$unread',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 11)),
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Greeting + avatar + info
                  Obx(() {
                    final name = controller.userName.value;
                    final initials = controller.avatarInitials.value;
                    final avatarUrl = controller.avatarUrl.value;
                    final email = controller.email.value;
                    final phone = controller.phone.value;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar Circle
                        SizedBox(
                          height: 54,
                          width: 54,
                          child: avatarUrl.isNotEmpty
                              ? ClipOval(
                                  child: Image.network(
                                    avatarUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        initials,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),

                        // Text info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(controller.greeting,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  )),
                              const SizedBox(height: 2),
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),

                              // Email
                              Row(
                                children: [
                                  const Icon(Icons.email_outlined,
                                      color: Colors.white70, size: 16),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      email,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),

                              // Phone
                              Row(
                                children: [
                                  const Icon(Icons.phone,
                                      color: Colors.white70, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    phone,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Drawer
/// ─────────────────────────────────────────────────────────────────────────
class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Obx(() => ListView(
              padding: EdgeInsets.zero,
              children: [
                const ListTile(
                  title: Text('Plan Pro',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                  subtitle: Text('Career & Jobs Assistant'),
                  leading: Icon(Icons.workspace_premium_rounded,
                      color: AppColors.primary),
                ),
                const Divider(),
                ...controller.drawerItems.map((item) {
                  final selected =
                      controller.selectedDrawerKey.value == item.key;
                  return ListTile(
                    leading: Icon(item.icon,
                        color: selected ? AppColors.primary : null),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? AppColors.primary : null,
                      ),
                    ),
                    selected: selected,
                    onTap: () {
                      Navigator.pop(context);
                      controller.onDrawerSelect(item.key);
                    },
                  );
                }),
              ],
            )),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Section Header (title + View all)
/// ─────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onViewAll});
  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        children: [
          Text(title, style: AppText.h2),
          const Spacer(),
          TextButton(
            onPressed: onViewAll,
            child: const Text('View all'),
          )
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Feature Grid (small icons)
/// ─────────────────────────────────────────────────────────────────────────
class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: .8,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = controller.features[index];
            return FeatureTile(
              title: item.title,
              icon: item.icon,
              onTap: () => controller.onFeatureTap(item),
            );
          },
          childCount: 8,
        ),
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  const FeatureTile(
      {required this.title, required this.icon, required this.onTap});
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 26, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Daily Tips (horizontal)
/// ─────────────────────────────────────────────────────────────────────────
class _TipsSection extends StatelessWidget {
  const _TipsSection({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final st = controller.tipsState.status.value;

      if (st == SectionStatus.loading) {
        return _HorizontalSkeletonList(
          itemCount: controller.skeletonTips,
          itemWidth: 260,
          itemHeight: 130,
        );
      }
      if (st == SectionStatus.error) {
        return _ErrorStrip(
          message: controller.tipsState.error.value,
          onRetry: () => controller.fetchTips(),
        );
      }

      // filter to "today only"
      final items = controller.tipsState.items;
      final today = DateTime.now();
      final todays =
          items.where((t) => DateUtils.isSameDay(t.date, today)).toList();

      if (todays.isEmpty) {
        return const _EmptyStrip(message: 'No tips yet. Check back tomorrow!');
      }

      // If you only want ONE card per day, pick the first
      final tip = todays.first;
      return SizedBox(
        height: 140,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [_TipCard(item: tip)],
        ),
      );
    });
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.item});
  final TipItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(item.body,
              style: AppText.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.tips_and_updates_rounded,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('Tip',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Courses (horizontal + load more)
/// ─────────────────────────────────────────────────────────────────────────
class _CoursesSection extends StatelessWidget {
  const _CoursesSection({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final st = controller.coursesState.status.value;

      if (st == SectionStatus.loading) {
        return _HorizontalSkeletonList(
            itemCount: controller.skeletonCourses,
            itemWidth: 210,
            itemHeight: 220);
      }
      if (st == SectionStatus.error) {
        return _ErrorStrip(
          message: controller.coursesState.error.value,
          onRetry: () => controller.fetchCourses(page: 1),
        );
      }
      if (st == SectionStatus.empty) {
        return const _EmptyStrip(message: 'No course recommendations yet.');
      }

      final items = controller.coursesState.items;
      return SizedBox(
        height: 240,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (_, i) {
            if (i == items.length) {
              // Load more tile
              if (!controller.coursesState.hasMore) {
                return const SizedBox(width: 1); // nothing
              }
              return _LoadMoreCard(onTap: controller.loadMoreCourses);
            }
            return _CourseCard(
                item: items[i],
                onSave: () => controller.toggleSaveCourse(items[i].id));
          },
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemCount: items.length + (controller.coursesState.hasMore ? 1 : 0),
        ),
      );
    });
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.item, required this.onSave});
  final CourseItem item;
  final VoidCallback onSave;

  Future<void> _openLink() async {
    final Uri url = Uri.parse(item.link);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // thumb
            Container(
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: item.thumb.startsWith('http')
                      ? NetworkImage(item.thumb)
                      : AssetImage(item.thumb) as ImageProvider,
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${item.provider} • ${item.level}', style: AppText.body),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    size: 18, color: Color(0xFFFFB300)),
                const SizedBox(width: 4),
                Text(item.rating.toStringAsFixed(1)),
                const Spacer(),

                // ✅ New Visit Button
                IconButton(
                  onPressed: _openLink,
                  icon: const Icon(Icons.link, color: Colors.blue),
                  tooltip: "Visit course",
                ),

                // bookmark button
                Obx(() => IconButton(
                      onPressed: onSave,
                      icon: Icon(
                          item.saved.value
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: AppColors.primary),
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Jobs (horizontal + load more)
/// ─────────────────────────────────────────────────────────────────────────
class _JobsSection extends StatelessWidget {
  const _JobsSection({required this.controller});
  final HomeController controller;

  String _ago(DateTime dt) {
    final d = DateTime.now().difference(dt).inDays;
    if (d <= 0) return 'Today';
    if (d == 1) return '1 day ago';
    return '$d days ago';
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final st = controller.jobsState.status.value;

      if (st == SectionStatus.loading) {
        return _HorizontalSkeletonList(
            itemCount: controller.skeletonJobs,
            itemWidth: 260,
            itemHeight: 150);
      }
      if (st == SectionStatus.error) {
        return _ErrorStrip(
          message: controller.jobsState.error.value,
          onRetry: () => controller.fetchJobs(page: 1),
        );
      }
      if (st == SectionStatus.empty) {
        return const _EmptyStrip(message: 'No jobs right now. Try refreshing.');
      }

      final items = controller.jobsState.items;
      return SizedBox(
        height: 240,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (_, i) {
            if (i == items.length) {
              if (!controller.jobsState.hasMore) {
                return const SizedBox(width: 1);
              }
              return _LoadMoreCard(onTap: controller.loadMoreJobs);
            }
            final it = items[i];
            return _JobCard(
              title: it.title,
              company: it.company,
              location: it.location,
              type: it.type,
              salary: it.salary,
              tags: it.tags,
              link: it.link,
              postedAgo: _ago(it.postedAt),
              saved: it.saved,
              onSave: () => controller.toggleSaveJob(it.id),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemCount: items.length + (controller.jobsState.hasMore ? 1 : 0),
        ),
      );
    });
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.salary,
    required this.tags,
    required this.postedAgo,
    required this.saved,
    required this.onSave,
    required this.link, // ✅ new field
  });

  final String title, company, location, type, salary, postedAgo, link;
  final List<String> tags;
  final RxBool saved;
  final VoidCallback onSave;

  Future<void> _openLink() async {
    final Uri url = Uri.parse(link);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + save
          Row(
            children: [
              Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              Obx(() => IconButton(
                    onPressed: onSave,
                    icon: Icon(
                        saved.value
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: AppColors.primary),
                  )),
            ],
          ),
          Text('$company • $location', style: AppText.body),
          const SizedBox(height: 4),
          Row(
            children: [
              _Chip(text: type, icon: Icons.work_outline_rounded),
              const SizedBox(width: 6),
              _Chip(text: salary, icon: Icons.payments_outlined),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              ...tags.take(2).map((t) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _Tag(text: t),
                  )),
              const Spacer(),
              Text(postedAgo, style: AppText.body),
            ],
          ),
          const SizedBox(height: 8),

          // ✅ Apply Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              icon:
                  const Icon(Icons.open_in_new, size: 18, color: Colors.white),
              label: const Text(
                "Apply",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.icon});
  final String text;
  final IconData icon;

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
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _LoadMoreCard extends StatelessWidget {
  const _LoadMoreCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
            SizedBox(height: 6),
            Text('Load more', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Skeletons / Empty / Error
/// ─────────────────────────────────────────────────────────────────────────
class _HorizontalSkeletonList extends StatelessWidget {
  const _HorizontalSkeletonList(
      {required this.itemCount,
      required this.itemWidth,
      required this.itemHeight});
  final int itemCount;
  final double itemWidth;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemHeight + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (_, __) =>
            _SkeletonBox(width: itemWidth, height: itemHeight, radius: 14),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: itemCount,
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox(
      {required this.width, required this.height, this.radius = 10});
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOut,
      builder: (context, t, _) {
        // simple shimmer-ish gradient
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, -1),
              end: Alignment(1 + 2 * t, 1),
              colors: const [
                Color(0xFFEFF1F5),
                Color(0xFFF7F8FA),
                Color(0xFFEFF1F5),
              ],
            ),
            border: Border.all(color: AppColors.border),
          ),
        );
      },
      onEnd: () {},
    );
  }
}

class _EmptyStrip extends StatelessWidget {
  const _EmptyStrip({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(message, style: AppText.body),
      ),
    );
  }
}

class _ErrorStrip extends StatelessWidget {
  const _ErrorStrip({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        border: Border.all(color: const Color(0xFFFFD5D5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: AppText.body)),
          const SizedBox(width: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
