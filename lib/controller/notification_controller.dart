// lib/controller/notification_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';

import '../helper_functions/snackbar_helper.dart';

/// Types of notifications your app can surface
enum NotificationType { job, quiz, tip, system, reminder }

String notificationTypeLabel(NotificationType t) {
  switch (t) {
    case NotificationType.job:
      return 'Jobs';
    case NotificationType.quiz:
      return 'Quiz';
    case NotificationType.tip:
      return 'Tips';
    case NotificationType.system:
      return 'System';
    case NotificationType.reminder:
      return 'Reminders';
  }
}

/// Model
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  bool read;
  final String? deepLink; // optional route/url
  final Map<String, dynamic>? meta;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.read = false,
    this.deepLink,
    this.meta,
  });

  IconData get icon {
    switch (type) {
      case NotificationType.job:
        return Icons.work_rounded;
      case NotificationType.quiz:
        return Icons.quiz_rounded;
      case NotificationType.tip:
        return Icons.tips_and_updates_rounded;
      case NotificationType.system:
        return Icons.notifications_active_rounded;
      case NotificationType.reminder:
        return Icons.alarm_rounded;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'title': title,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
        'deepLink': deepLink,
        'meta': meta,
      };

  static AppNotification fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'],
        type: NotificationType.values[
            (j['type'] ?? 0).clamp(0, NotificationType.values.length - 1)],
        title: j['title'] ?? '',
        message: j['message'] ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
        read: j['read'] ?? false,
        deepLink: j['deepLink'],
        meta: (j['meta'] as Map?)?.cast<String, dynamic>(),
      );
}

/// Controller
class NotificationController extends GetxController {
  static const _boxKey = 'notifications::list';
  final _box = GetStorage();

  // State
  final notifications = <AppNotification>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  // Filters
  final query = ''.obs;
  final onlyUnread = false.obs;
  final typeFilter = <NotificationType>{}.obs; // empty = all

  // Computed
  int get unreadCount => notifications.where((n) => !n.read).length;

  List<AppNotification> get visible {
    final q = query.value.trim().toLowerCase();
    return notifications
        .where((n) => !onlyUnread.value || !n.read)
        .where((n) => typeFilter.isEmpty || typeFilter.contains(n.type))
        .where((n) =>
            q.isEmpty ||
            n.title.toLowerCase().contains(q) ||
            n.message.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  void onInit() {
    super.onInit();
    _restore(); // load what we have, no dummy fetch
  }

  Future<void> refreshNotifications() async {
    //await fetchNotifications();
    SnackbarHelper.success('Refreshed', 'Notifications updated.');
  }

  static const int _maxStored = 200;

  String _genId() => 'n_${DateTime.now().millisecondsSinceEpoch}';

// Public: create & store a notification
  void push({
    required NotificationType type,
    required String title,
    required String message,
    String? deepLink,
    Map<String, dynamic>? meta,
    bool markRead = false,
    bool toast = false, // optionally show a snack
  }) {
    final n = AppNotification(
      id: _genId(),
      type: type,
      title: title,
      message: message,
      createdAt: DateTime.now(),
      read: markRead,
      deepLink: deepLink,
      meta: meta,
    );
    notifications.insert(0, n); // newest first
    if (notifications.length > _maxStored) {
      notifications.removeRange(_maxStored, notifications.length);
    }
    _persist();
    if (toast) {
      SnackbarHelper.info('Notification', title);
    }
  }

// Optional typed convenience wrappers
  void pushSystem(String title, String message,
      {String? deepLink, Map<String, dynamic>? meta, bool markRead = false}) {
    push(
        type: NotificationType.system,
        title: title,
        message: message,
        deepLink: deepLink,
        meta: meta,
        markRead: markRead);
  }

  void pushJob(String title, String message,
      {String? deepLink, Map<String, dynamic>? meta}) {
    push(
        type: NotificationType.job,
        title: title,
        message: message,
        deepLink: deepLink,
        meta: meta);
  }

  void pushQuiz(String title, String message,
      {String? deepLink, Map<String, dynamic>? meta}) {
    push(
        type: NotificationType.quiz,
        title: title,
        message: message,
        deepLink: deepLink,
        meta: meta);
  }

  void pushTip(String title, String message,
      {String? deepLink, Map<String, dynamic>? meta}) {
    push(
        type: NotificationType.tip,
        title: title,
        message: message,
        deepLink: deepLink,
        meta: meta);
  }

  void pushReminder(String title, String message,
      {String? deepLink, Map<String, dynamic>? meta}) {
    push(
        type: NotificationType.reminder,
        title: title,
        message: message,
        deepLink: deepLink,
        meta: meta);
  }

  // Actions
  void setQuery(String v) => query.value = v;

  void toggleOnlyUnread(bool v) => onlyUnread.value = v;

  void toggleType(NotificationType t) {
    if (typeFilter.contains(t)) {
      typeFilter.remove(t);
    } else {
      typeFilter.add(t);
    }
  }

  void clearFilters() {
    query.value = '';
    onlyUnread.value = false;
    typeFilter.clear();
  }

  void markAsRead(String id) {
    final i = notifications.indexWhere((e) => e.id == id);
    if (i >= 0 && !notifications[i].read) {
      notifications[i].read = true;
      notifications.refresh();
      _persist();
    }
  }

  void markAsUnread(String id) {
    final i = notifications.indexWhere((e) => e.id == id);
    if (i >= 0 && notifications[i].read) {
      notifications[i].read = false;
      notifications.refresh();
      _persist();
    }
  }

  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifications.refresh();
    _persist();
    SnackbarHelper.info('All caught up', 'All notifications marked as read.');
  }

  void deleteNotification(String id) {
    notifications.removeWhere((e) => e.id == id);
    _persist();
    SnackbarHelper.info('Deleted', 'Notification removed.');
  }

  void clearAll() {
    notifications.clear();
    _persist();
  }

  /// Optional: handle deep-link navigation when tapping a notification
  void openNotification(AppNotification n) {
    markAsRead(n.id);
    if ((n.deepLink ?? '').isNotEmpty) {
      // Replace with your routing logic, e.g.: Get.toNamed(n.deepLink!)
      SnackbarHelper.info('Open', 'Navigate to ${n.deepLink}');
    }
  }

  // Utilities
  String relativeTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    final weeks = (diff.inDays / 7).floor();
    return '${weeks}w ago';
  }

  // Persistence
  void _persist() {
    final arr = notifications.map((e) => e.toJson()).toList();
    _box.write(_boxKey, jsonEncode(arr));
  }

  void _restore() {
    final raw = _box.read(_boxKey);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) =>
              AppNotification.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
      // sort newest first
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifications.assignAll(list);
    } catch (_) {
      // ignore corrupted cache
    }
  }
}
