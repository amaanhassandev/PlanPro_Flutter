// lib/controller/skill_courses_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/data/skill_courses_api.dart';
import '../helper_functions/snackbar_helper.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models & Enums
/// ─────────────────────────────────────────────────────────────────────────
enum CourseLevel { beginner, intermediate, advanced }

enum CoursePriceType { free, paid }

enum CourseSortBy { relevance, rating, newest, duration, popularity }

String courseLevelLabel(CourseLevel l) {
  switch (l) {
    case CourseLevel.beginner:
      return 'Beginner';
    case CourseLevel.intermediate:
      return 'Intermediate';
    case CourseLevel.advanced:
      return 'Advanced';
  }
}

CourseLevel _levelFrom(dynamic v) {
  if (v is String) {
    switch (v) {
      case 'beginner':
        return CourseLevel.beginner;
      case 'intermediate':
        return CourseLevel.intermediate;
      case 'advanced':
        return CourseLevel.advanced;
    }
  } else if (v is num) {
    final i = v.toInt().clamp(0, CourseLevel.values.length - 1);
    return CourseLevel.values[i];
  }
  return CourseLevel.beginner;
}

CoursePriceType _priceFrom(dynamic v) {
  if (v is String && v.toLowerCase() == 'free') return CoursePriceType.free;
  return CoursePriceType.paid;
}

class Course {
  final String id;
  final String title;
  final String platform; // Coursera, Udemy, etc.
  final String skill; // Resume, Interview, Communication, etc.
  final double rating; // 0–5
  final CourseLevel level;
  final CoursePriceType priceType;
  final int durationHrs; // total hours
  final String url;
  final List<String> tags; // e.g., ["ATS", "Templates"]
  final String? thumbnail; // optional image url
  final int popularity; // arbitrary for demo

  Course({
    required this.id,
    required this.title,
    required this.platform,
    required this.skill,
    required this.rating,
    required this.level,
    required this.priceType,
    required this.durationHrs,
    required this.url,
    this.tags = const [],
    this.thumbnail,
    this.popularity = 0,
  });

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] as String,
        title: j['title'] as String,
        platform: j['platform'] as String,
        skill: j['skill'] as String,
        rating: (j['rating'] as num).toDouble(),
        level: _levelFrom(j['level']),
        priceType: _priceFrom(j['priceType']),
        durationHrs: (j['durationHrs'] as num).toInt(),
        url: j['url'] as String,
        tags: List<String>.from((j['tags'] as List?) ?? const []),
        thumbnail: j['thumbnail'] as String?,
        popularity: (j['popularity'] as num? ?? 0).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'platform': platform,
        'skill': skill,
        'rating': rating,
        'level': level.index,
        'priceType': priceType == CoursePriceType.free ? 'free' : 'paid',
        'durationHrs': durationHrs,
        'url': url,
        'tags': tags,
        'thumbnail': thumbnail,
        'popularity': popularity,
      };
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class SkillCoursesController extends GetxController {
  static const _boxBookmarks = 'courses::bookmarks';

  final _box = GetStorage();

  /// Source list (after “API” fetch)
  final all = <Course>[].obs;

  // UI state
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final error = RxnString();

  // Filters
  final query = ''.obs;
  final selectedSkill = RxnString();
  final selectedPlatform = RxnString();
  final selectedLevel = Rxn<CourseLevel>();
  final minRating = 0.0.obs;
  final onlyFree = false.obs;

  /// Sort
  final sortBy = CourseSortBy.relevance.obs;

  /// Bookmarks
  final bookmarks = <String>{}.obs;

  /// Predefined filter options (extend freely)
  final RxList<String> skills = <String>[].obs;
  final RxList<String> platforms = <String>[].obs;

  late final SkillCoursesApi _api;

  // Scroll
  final ScrollController scrollController = ScrollController();

  // Paging
  final page = 1.obs;
  final limit = 20.obs;

  @override
  void onInit() {
    super.onInit();
    _api = SkillCoursesApi(ApiClient());
    _restoreBookmarks();
    _primeFiltersAndLoad();

    // Debounce search input to avoid spamming API
    debounce<String>(query, (_) => fetchFirstPage(),
        time: const Duration(milliseconds: 400));

    // Infinite scroll listener
    scrollController.addListener(() {
      final pos = scrollController.position;
      if (!isLoading.value &&
          !isLoadingMore.value &&
          hasMore.value &&
          pos.pixels >= pos.maxScrollExtent - 240) {
        fetchNextPage();
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> _primeFiltersAndLoad() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.fetchSkills(),
        _api.fetchPlatforms(),
      ]);
      skills.assignAll(results[0]);
      platforms.assignAll(results[1]);

      await fetchFirstPage();
    } catch (e) {
      error.value = 'Failed to load courses';
    } finally {
      isLoading.value = false;
    }
  }

  // --- Paging fetchers ---
  Future<void> fetchFirstPage() async {
    try {
      isLoading.value = true;
      error.value = null;
      page.value = 1;

      final p = await _api.fetch(
        q: query.value,
        skill: selectedSkill.value,
        platform: selectedPlatform.value,
        level: _levelToString(selectedLevel.value),
        minRating: minRating.value > 0 ? minRating.value : null,
        onlyFree: onlyFree.value,
        sortBy: _sortToString(sortBy.value),
        page: page.value,
        limit: limit.value,
      );

      all.assignAll(p.items);
      hasMore.value = p.hasMore;
    } catch (e) {
      error.value = 'Failed to load courses';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchNextPage() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    try {
      isLoadingMore.value = true;
      final nextPage = page.value + 1;

      final p = await _api.fetch(
        q: query.value,
        skill: selectedSkill.value,
        platform: selectedPlatform.value,
        level: _levelToString(selectedLevel.value),
        minRating: minRating.value > 0 ? minRating.value : null,
        onlyFree: onlyFree.value,
        sortBy: _sortToString(sortBy.value),
        page: nextPage,
        limit: limit.value,
      );

      if (p.items.isNotEmpty) {
        all.addAll(p.items);
        page.value = nextPage;
      }
      hasMore.value = p.hasMore;
    } catch (e) {
      // optional: show a small toast
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshCourses() async {
    try {
      isRefreshing.value = true;
      await fetchFirstPage();
      SnackbarHelper.info('Refreshed', 'Courses list updated.');
    } finally {
      isRefreshing.value = false;
    }
  }

  String _levelToString(CourseLevel? l) {
    switch (l) {
      case CourseLevel.beginner:
        return 'beginner';
      case CourseLevel.intermediate:
        return 'intermediate';
      case CourseLevel.advanced:
        return 'advanced';
      default:
        return '';
    }
  }

  /// Swap with your repository later. Keep filters separate for UX.

  String _sortToString(CourseSortBy s) {
    switch (s) {
      case CourseSortBy.relevance:
        return 'relevance';
      case CourseSortBy.rating:
        return 'rating';
      case CourseSortBy.newest:
        return 'newest';
      case CourseSortBy.duration:
        return 'duration';
      case CourseSortBy.popularity:
        return 'popularity';
    }
  }

  // visible getter no longer filters; server did it.
  List<Course> get visible => List.unmodifiable(all);

  // --- setters that refetch server ---
  void setQuery(String v) => query.value = v;

  void setSkill(String? v) {
    selectedSkill.value = v?.isEmpty == true ? null : v;
    fetchFirstPage();
  }

  void setPlatform(String? v) {
    selectedPlatform.value = v?.isEmpty == true ? null : v;
    fetchFirstPage();
  }

  void setLevel(CourseLevel? v) {
    selectedLevel.value = v;
    fetchFirstPage();
  }

  void setMinRating(double v) {
    minRating.value = v;
    fetchFirstPage();
  }

  void setOnlyFree(bool v) {
    onlyFree.value = v;
    fetchFirstPage();
  }

  void setSort(CourseSortBy s) {
    sortBy.value = s;
    fetchFirstPage();
  }

  void clearFilters() {
    query.value = '';
    selectedSkill.value = null;
    selectedPlatform.value = null;
    selectedLevel.value = null;
    minRating.value = 0;
    onlyFree.value = false;
    sortBy.value = CourseSortBy.relevance;
    fetchFirstPage();
  }

  /// Bookmarks
  void toggleBookmark(String courseId) {
    if (bookmarks.contains(courseId)) {
      bookmarks.remove(courseId);
      SnackbarHelper.info('Removed', 'Course removed from saved.');
    } else {
      bookmarks.add(courseId);
      SnackbarHelper.success('Saved', 'Course added to your saved list.');
    }
    _persistBookmarks();
  }

  bool isBookmarked(String id) => bookmarks.contains(id);

  void _persistBookmarks() =>
      _box.write(_boxBookmarks, bookmarks.toList(growable: false));

  void _restoreBookmarks() {
    final raw = _box.read(_boxBookmarks);
    if (raw is List) {
      bookmarks.addAll(raw.map((e) => e.toString()));
    }
  }

  /// Open in browser
  Future<void> openCourse(String url) async {
    final Uri uri = Uri.parse(url);

    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        SnackbarHelper.warning('Link', 'Could not open the course link.');
      }
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to open the course link.');
    }
  }
}
