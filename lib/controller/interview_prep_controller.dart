// lib/controller/interview_prep_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/data/interview_api.dart' as api;
import '../helper_functions/snackbar_helper.dart';

/// Label helpers using API enums
String difficultyLabel(api.PrepDifficulty d) {
  switch (d) {
    case api.PrepDifficulty.easy:
      return 'Beginner';
    case api.PrepDifficulty.medium:
      return 'Intermediate';
    case api.PrepDifficulty.hard:
      return 'Advanced';
  }
}

String resourceTypeLabel(api.ResourceType t) {
  switch (t) {
    case api.ResourceType.article:
      return 'Article';
    case api.ResourceType.video:
      return 'Video';
    case api.ResourceType.checklist:
      return 'Checklist';
  }
}

/// Local-only model
class StudyPlanItem {
  final int day; // 1..7
  final String title;
  final List<String> resourceIds;
  final List<String> questionIds; // reserved for future
  final int estimateMin;
  StudyPlanItem({
    required this.day,
    required this.title,
    this.resourceIds = const [],
    this.questionIds = const [],
    required this.estimateMin,
  });
}

class InterviewPrepController extends GetxController {
  // Storage keys
  static const _kBoxBookRes = 'interview::bookmarked_resources';
  static const _kBoxBookQ = 'interview::bookmarked_questions';
  static const _kBoxDoneRes = 'interview::done_resources';
  static const _kBoxDoneQ = 'interview::done_questions';
  static const _kBoxRole = 'interview::role';
  static const _kBoxFilters = 'interview::filters';

  final _box = GetStorage();

  /// Roles (UI pills)
  final roles = const [
    {'key': 'frontend', 'label': 'Frontend Dev'},
    {'key': 'backend', 'label': 'Backend Dev'},
    {'key': 'mobile', 'label': 'Mobile Dev'},
    {'key': 'data', 'label': 'Data Analyst'},
    {'key': 'uiux', 'label': 'UI/UX'},
    {'key': 'marketing', 'label': 'Marketing'},
    {'key': 'pm', 'label': 'Product Manager'},
  ];

  /// Datasets (use API types!)
  final topics = <api.PrepTopic>[].obs;
  final resources = <api.PrepResource>[].obs;
  final tips = <api.PrepTip>[].obs;

  // Filters & state
  final roleKey = RxnString();
  final query = ''.obs;
  final diffFilter = <api.PrepDifficulty>{}.obs; // API enum here
  final topicFilter = <String>{}.obs;

  // Progress/bookmarks
  final bookmarkedResourceIds = <String>{}.obs;
  final bookmarkedQuestionIds = <String>{}.obs;
  final doneResourceIds = <String>{}.obs;
  final practicedQuestionIds = <String>{}.obs;

  // Plan
  final weeklyPlan = <StudyPlanItem>[].obs;

  // Loading/error
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final error = RxnString();
  final lastUpdated = Rxn<DateTime>();

  // Pagination for resources
  int _page = 0;
  final int _pageSize = 30;

  late final api.InterviewApi _api;

  @override
  void onInit() {
    super.onInit();
    _api = api.InterviewApi(ApiClient());
    _restorePersistedState();
    fetchAll(reset: true);

    // auto-refresh when filters change
    everAll([roleKey, query, diffFilter, topicFilter], (_) {
      fetchAll(reset: true);
    });
  }

  /// Backend fetch (topics + resources + tips) with pagination on resources
  Future<void> fetchAll({bool reset = false}) async {
    if (reset) {
      isLoading.value = true;
      error.value = null;
      _page = 0;
      hasMore.value = true;
    } else {
      if (!hasMore.value || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    try {
      if (reset) {
        // topics
        final t = await _api.fetchTopics();
        topics.assignAll(t); // same type now

        // resources page 0
        final r = await _api.fetchResources(
          roleKey: roleKey.value,
          query: query.value,
          difficulties:
              diffFilter.isEmpty ? null : diffFilter.toSet(), // API enum
          topics: topicFilter.isEmpty ? null : topicFilter.toSet(),
          page: 0,
          pageSize: _pageSize,
        );
        final List<api.PrepResource> firstPage =
            (r['items'] as List).cast<api.PrepResource>();
        resources.assignAll(firstPage);
        hasMore.value = (r['hasMore'] as bool? ?? false);
        _page = hasMore.value ? 1 : 0;

        // tips (not paginated)
        final tt = await _api.fetchTips(
          query: query.value,
          topics: topicFilter.isEmpty ? null : topicFilter.toSet(),
          limit: 50,
        );
        tips.assignAll(tt);
      } else {
        // load more resources
        final r = await _api.fetchResources(
          roleKey: roleKey.value,
          query: query.value,
          difficulties: diffFilter.isEmpty ? null : diffFilter.toSet(),
          topics: topicFilter.isEmpty ? null : topicFilter.toSet(),
          page: _page,
          pageSize: _pageSize,
        );
        final more = (r['items'] as List).cast<api.PrepResource>();
        resources.addAll(more);
        hasMore.value = (r['hasMore'] as bool? ?? false);
        if (hasMore.value) _page += 1;
      }

      lastUpdated.value = DateTime.now();
    } catch (e) {
      error.value = 'Could not load interview prep.';
      SnackbarHelper.error('Error', 'Failed to load interview prep.');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreResources() => fetchAll(reset: false);

  /// Filters
  void setRole(String? key) {
    roleKey.value = key?.isEmpty == true ? null : key;
    _persistRole();
  }

  void setQuery(String v) => query.value = v;

  void toggleDifficulty(api.PrepDifficulty d) {
    if (diffFilter.contains(d)) {
      diffFilter.remove(d);
    } else {
      diffFilter.add(d);
    }
    _persistFilters();
  }

  void toggleTopic(String id) {
    if (topicFilter.contains(id)) {
      topicFilter.remove(id);
    } else {
      topicFilter.add(id);
    }
    _persistFilters();
  }

  void clearFilters() {
    query.value = '';
    diffFilter.clear();
    topicFilter.clear();
    _persistFilters();
  }

  /// Derived for UI (server already filters; this is a soft client search)
  List<api.PrepResource> filteredResources() {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return resources;
    return resources.where((r) {
      final hay = '${r.title} ${r.summary} ${r.source}'.toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  List<api.PrepTip> filteredTips() {
    final s = query.value.trim().toLowerCase();
    if (s.isEmpty && topicFilter.isEmpty) return tips;
    return tips.where((t) {
      if (topicFilter.isNotEmpty && !t.topicIds.any(topicFilter.contains)) {
        return false;
      }
      if (s.isNotEmpty && !t.text.toLowerCase().contains(s)) return false;
      return true;
    }).toList();
  }

  /// Bookmarks & progress
  void toggleBookmarkResource(String id) {
    if (bookmarkedResourceIds.contains(id)) {
      bookmarkedResourceIds.remove(id);
      SnackbarHelper.info('Removed', 'Resource removed from bookmarks.');
    } else {
      bookmarkedResourceIds.add(id);
      SnackbarHelper.success('Saved', 'Resource added to bookmarks.');
    }
    _persistBookmarks();
  }

  void toggleBookmarkQuestion(String id) {
    if (bookmarkedQuestionIds.contains(id)) {
      bookmarkedQuestionIds.remove(id);
      SnackbarHelper.info('Removed', 'Question removed from bookmarks.');
    } else {
      bookmarkedQuestionIds.add(id);
      SnackbarHelper.success('Saved', 'Question added to bookmarks.');
    }
    _persistBookmarks();
  }

  void markResourceDone(String id) {
    if (doneResourceIds.add(id)) {
      _persistProgress();
      SnackbarHelper.success('Completed', 'Marked resource as completed.');
    }
  }

  void markQuestionPracticed(String id) {
    if (practicedQuestionIds.add(id)) {
      _persistProgress();
      SnackbarHelper.success('Practiced', 'Marked question as practiced.');
    }
  }

  void resetProgress() {
    doneResourceIds.clear();
    practicedQuestionIds.clear();
    _persistProgress();
    SnackbarHelper.info('Reset', 'Progress cleared.');
  }

  /// Persistence
  void _persistBookmarks() {
    _box.write(_kBoxBookRes, jsonEncode(bookmarkedResourceIds.toList()));
    _box.write(_kBoxBookQ, jsonEncode(bookmarkedQuestionIds.toList()));
  }

  void _persistProgress() {
    _box.write(_kBoxDoneRes, jsonEncode(doneResourceIds.toList()));
    _box.write(_kBoxDoneQ, jsonEncode(practicedQuestionIds.toList()));
  }

  void _persistRole() => _box.write(_kBoxRole, roleKey.value);

  void _persistFilters() {
    _box.write(
      _kBoxFilters,
      jsonEncode({
        'diff': diffFilter.map((e) => e.index).toList(),
        'topics': topicFilter.toList(),
        'query': query.value,
      }),
    );
  }

  void _restorePersistedState() {
    final br = _box.read(_kBoxBookRes);
    final bq = _box.read(_kBoxBookQ);
    if (br is String) {
      bookmarkedResourceIds.addAll(List<String>.from(jsonDecode(br) as List));
    }
    if (bq is String) {
      bookmarkedQuestionIds.addAll(List<String>.from(jsonDecode(bq) as List));
    }

    final dr = _box.read(_kBoxDoneRes);
    final dq = _box.read(_kBoxDoneQ);
    if (dr is String) {
      doneResourceIds.addAll(List<String>.from(jsonDecode(dr) as List));
    }
    if (dq is String) {
      practicedQuestionIds.addAll(List<String>.from(jsonDecode(dq) as List));
    }

    final rk = _box.read(_kBoxRole);
    if (rk is String && rk.isNotEmpty) roleKey.value = rk;

    final f = _box.read(_kBoxFilters);
    if (f is String) {
      try {
        final j = jsonDecode(f);
        final diffs = (j['diff'] as List?)?.cast<int>() ?? [];
        diffFilter.addAll(diffs.map((i) => api.PrepDifficulty.values[i]));
        topicFilter.addAll((j['topics'] as List?)?.cast<String>() ?? []);
        query.value = (j['query'] ?? '').toString();
      } catch (_) {}
    }
  }
}
