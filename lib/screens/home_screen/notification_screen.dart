// lib/screens/notification/notification_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/notification_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final NotificationController c = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Obx(() {
        final loading = c.isLoading.value;
        final items = c.visible;
        return RefreshIndicator(
          onRefresh: c.refreshNotifications,
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(child: _Header(controller: c)),
              // Search + filters
              SliverToBoxAdapter(child: _FiltersBar(controller: c)),
              // Content
              if (loading)
                const SliverToBoxAdapter(child: _SkeletonList())
              else if (items.isEmpty)
                const SliverToBoxAdapter(child: _EmptyState())
              else
                SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final n = items[i];
                    return Dismissible(
                      key: ValueKey(n.id),
                      background: _swipeBg(
                        Icons.delete_outline,
                        const Color(0xFFEF4444),
                        Alignment.centerLeft,
                      ),
                      secondaryBackground: _swipeBg(
                        n.read
                            ? Icons.mark_email_unread
                            : Icons.mark_email_read,
                        AppColors.primary,
                        Alignment.centerRight,
                      ),
                      onDismissed: (_) => c.deleteNotification(n.id),
                      confirmDismiss: (dir) async {
                        if (dir == DismissDirection.startToEnd) {
                          // delete
                          return true;
                        } else {
                          // toggle read
                          n.read ? c.markAsUnread(n.id) : c.markAsRead(n.id);
                          return false;
                        }
                      },
                      child: _NotificationTile(
                        notification: n,
                        onTap: () => c.openNotification(n),
                        onMore: () => _showItemMenu(context, c, n),
                        timeLabel: c.relativeTime(n.createdAt),
                      ),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final hasUnread = c.unreadCount > 0;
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
                    onPressed: c.clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Clear filters'),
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
                    onPressed: hasUnread ? c.markAllRead : null,
                    icon: const Icon(Icons.done_all_rounded),
                    label: Obx(() => Text('Mark all read (${c.unreadCount})')),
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

  void _showItemMenu(
    BuildContext context,
    NotificationController c,
    AppNotification n,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              ListTile(
                leading: Icon(n.read
                    ? Icons.mark_email_unread
                    : Icons.mark_email_read_rounded),
                title: Text(n.read ? 'Mark as unread' : 'Mark as read'),
                onTap: () {
                  Navigator.pop(context);
                  n.read ? c.markAsUnread(n.id) : c.markAsRead(n.id);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  c.deleteNotification(n.id);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

Widget _swipeBg(IconData icon, Color color, Alignment align) {
  return Container(
    alignment: align,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: color.withOpacity(.08),
    child: Icon(icon, color: color),
  );
}

/// Header with gradient, count and quick actions
class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final NotificationController controller;

  @override
  Widget build(BuildContext context) {
    const h = 240.0;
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
          const ShapeBackdrop(seed: 321),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Obx(() => Column(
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
                                  'Notifications',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Reload',
                                  onPressed: controller.refreshNotifications,
                                  icon: const Icon(Icons.refresh,
                                      color: Colors.white),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${controller.unreadCount} unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const _HeaderChip('Swipe to delete'),
                            const SizedBox(height: 4),
                            const _HeaderChip('Tap for details & actions'),
                          ],
                        )),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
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
      margin: const EdgeInsets.only(top: 4),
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

/// Search & filter controls
class _FiltersBar extends StatelessWidget {
  const _FiltersBar({required this.controller});
  final NotificationController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: controller.setQuery,
                  decoration: InputDecoration(
                    hintText: 'Search notifications…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Obx(() => _UnreadToggle(
                    value: controller.onlyUnread.value,
                    onChanged: controller.toggleOnlyUnread,
                  )),
            ],
          ),
          const SizedBox(height: 10),
          // Type filter chips
          Obx(() {
            return Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: -6,
                children: NotificationType.values.map((t) {
                  final active = controller.typeFilter.contains(t);
                  return ChoiceChip(
                    label: Text(notificationTypeLabel(t)),
                    selected: active,
                    onSelected: (_) => controller.toggleType(t),
                    selectedColor: AppColors.primarySoft,
                    labelStyle: TextStyle(
                      color: active ? AppColors.primary : Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: active ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    backgroundColor: Colors.white,
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UnreadToggle extends StatelessWidget {
  const _UnreadToggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Only show unread',
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          width: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            value ? Icons.mark_email_unread : Icons.mark_email_read_outlined,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// Individual tile
class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onMore,
    required this.timeLabel,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onMore;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primarySoft,
                child: Icon(n.icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.bodyBold),
                        ),
                        const SizedBox(width: 8),
                        Text(timeLabel, style: AppText.muted),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(n.message, style: AppText.body),
                    // if ((n.deepLink ?? '').isNotEmpty) ...[
                    //   const SizedBox(height: 8),
                    //   Container(
                    //     padding: const EdgeInsets.symmetric(
                    //         horizontal: 8, vertical: 6),
                    //     decoration: BoxDecoration(
                    //       color: const Color(0xFFF3F4F6),
                    //       borderRadius: BorderRadius.circular(999),
                    //       border: Border.all(color: AppColors.border),
                    //     ),
                    //     child: Text('Open: ${n.deepLink}',
                    //         style: const TextStyle(
                    //             fontSize: 12, fontWeight: FontWeight.w700)),
                    //   ),
                    // ],
                    const SizedBox(height: 2),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                children: [
                  IconButton(
                    onPressed: onMore,
                    icon: const Icon(Icons.more_vert),
                  ),
                  if (!n.read)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty & loading
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.inbox_outlined, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'You are all caught up! New notifications will appear here.',
                style: AppText.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        5,
        (i) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Container(
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBar(width: 180),
                      const SizedBox(height: 8),
                      _shimmerBar(width: 240),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shimmerBar({double width = 160, double height = 14}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
