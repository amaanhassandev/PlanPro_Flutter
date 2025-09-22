import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:plan_pro/controller/auth_controller.dart';
import 'package:plan_pro/screens/home_screen/career_roadmap_screen.dart';
import 'package:plan_pro/screens/home_screen/cover_letter_generator_screen.dart';
import 'package:plan_pro/screens/home_screen/job_match_screen.dart';
import 'package:plan_pro/screens/home_screen/mock_interview_screen.dart';
import 'package:plan_pro/screens/home_screen/quiz_screen.dart';
import 'package:plan_pro/screens/home_screen/resume_analysis_screen.dart';
import 'package:plan_pro/screens/home_screen/resume_screen.dart';
import 'package:plan_pro/screens/setting_screen/about_us_screen.dart';

import '../firebase_repo/auth_repo.dart';
import '../helper_functions/api_client.dart';
import '../helper_functions/data/job_api.dart';
import '../helper_functions/data/skill_courses_api.dart';
import '../helper_functions/data/tips_api.dart';
import '../model/user_model.dart';
import '../screens/auth_screen/career_setup_intro_screen.dart';
import '../screens/home_screen/daily_tips_screen.dart';
import '../screens/home_screen/interview_pre_screen.dart';
import '../screens/home_screen/skill_courses_screen.dart';
import '../screens/setting_screen/privact_policy_screen.dart';
import '../screens/setting_screen/profile_screen.dart';
import '../screens/setting_screen/terms_of_service.dart';

import '../controller/daily_tips_controller.dart'
    show TipCategory, tipCategoryLabel;

import '../controller/skill_courses_controller.dart'
    show Course, courseLevelLabel;

import '../controller/job_match_controller.dart'
    show JobRepository, jobTypeLabel;

/// Basic section lifecycle
enum SectionStatus { idle, loading, loaded, empty, error }

/// Generic section state
class SectionState<T> {
  final Rx<SectionStatus> status = SectionStatus.idle.obs;
  final RxString error = ''.obs;
  final RxList<T> items = <T>[].obs;

  // for horizontal "view more" / paging
  int page = 1;
  bool hasMore = true;
  DateTime? lastUpdated;

  void setLoading() {
    status.value = SectionStatus.loading;
    error.value = '';
  }

  void setData(List<T> data, {bool append = false}) {
    if (append) {
      items.addAll(data);
    } else {
      items.assignAll(data);
    }
    hasMore = data.isNotEmpty;
    lastUpdated = DateTime.now();
    status.value = items.isEmpty ? SectionStatus.empty : SectionStatus.loaded;
  }

  void setEmpty() {
    items.clear();
    hasMore = false;
    status.value = SectionStatus.empty;
  }

  void setError(String message) {
    error.value = message;
    status.value = SectionStatus.error;
  }

  void reset() {
    status.value = SectionStatus.idle;
    error.value = '';
    items.clear();
    page = 1;
    hasMore = true;
    lastUpdated = null;
  }
}

/// Drawer item model
class DrawerItem {
  final String key;
  final String title;
  final IconData icon;
  DrawerItem({required this.key, required this.title, required this.icon});
}

/// Feature grid item
class FeatureItem {
  final String key;
  final String title;
  final IconData icon;
  FeatureItem({required this.key, required this.title, required this.icon});
}

/// Tip card model
class TipItem {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  TipItem(
      {required this.id,
      required this.title,
      required this.body,
      required this.date});
}

/// Course card model
class CourseItem {
  final String id;
  final String title;
  final String provider;
  final String level; // Beginner / Intermediate / Advanced
  final int durationMinutes;
  final double rating; // 0..5
  final String thumb; // asset or network
  final RxBool saved = false.obs;
  final String link;

  CourseItem({
    required this.id,
    required this.title,
    required this.provider,
    required this.level,
    required this.durationMinutes,
    required this.rating,
    required this.thumb,
    required this.link,
  });
}

/// Job card model
class JobItem {
  final String id;
  final String title;
  final String company;
  final String location;
  final String type; // Full-time / Remote / Internship...
  final String salary; // "PKR 120k–180k" etc
  final DateTime postedAt;
  final List<String> tags;
  final String link; // ✅ new field
  final RxBool saved = false.obs;

  JobItem({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.salary,
    required this.postedAt,
    required this.tags,
    required this.link, // ✅ added in constructor
  });
}

class HomeController extends GetxController {
  // ── App bar / user header
  final RxString userName = ''.obs;
  final RxString avatarInitials = 'U'.obs;
  final RxInt unreadNotifications = 0.obs;
  final RxString email = ''.obs;
  final RxString phone = ''.obs;

  final FirebaseAuthRepository _authRepo = Get.find<FirebaseAuthRepository>();
  final isLoading = false.obs;
  final Rxn<UserProfile> profile = Rxn<UserProfile>();
  final RxString avatarUrl = ''.obs;

  StreamSubscription<User?>? _authSub;

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    if (h < 21) return 'Good evening';
    return 'Good night';
  }

  // ── Drawer
  final drawerItems = <DrawerItem>[
    DrawerItem(key: 'home', title: 'Home', icon: Icons.home_rounded),
    DrawerItem(key: 'profile', title: 'Profile', icon: Icons.person_rounded),
    DrawerItem(
      key: 'onboarding',
      title: 'Career Setup',
      icon: Icons.fact_check_rounded, // suitable icon for onboarding/setup
    ),
    DrawerItem(key: 'about', title: 'About us', icon: Icons.info_rounded),
    DrawerItem(
        key: 'privacy',
        title: 'Privacy policy',
        icon: Icons.privacy_tip_rounded),
    DrawerItem(
        key: 'terms', title: 'Terms & Conditions', icon: Icons.article_rounded),
    DrawerItem(key: 'logout', title: 'Logout', icon: Icons.logout_rounded),
  ];

  final RxString selectedDrawerKey = 'home'.obs;

  late final TipsApi _tipsApi;

  late final SkillCoursesApi _coursesApi;
  final List<Course> _coursesCache = [];
  static const int _coursesPageSize = 6;
  static const String _fallbackCourseThumb =
      'https://d1csarkz8obe9u.cloudfront.net/posterpreviews/online-course-youtube-thumbnail-design-template-510d40e9c62f9dd5e580c746b3d07159_screen.jpg?ts=1747678223';

  late final JobRepository _jobRepo;
  static const int _jobsPageSize = 8;

  void onDrawerSelect(String key) {
    selectedDrawerKey.value = key;

    switch (key) {
      case 'home':
        Get.back();
        break;
      case 'profile':
        Get.to(() => ProfileScreen());
        break;
      case 'onboarding':
        Get.to(() => const CareerSetupIntroScreen(),
            arguments: {'entry': 'drawer'});
        break;
      case 'about':
        Get.to(() => AboutUsScreen());
        break;
      case 'privacy':
        Get.to(() => const PrivacyPolicyScreen());
        break;
      case 'terms':
        Get.to(() => TermsOfServiceScreen());
      case 'logout':
        // You can add a dialog or direct logout logic
        logout();

        break;
    }
  }

  void logout() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Confirm Logout",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Are you sure you want to log out?",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),

            // ✅ Logout button (red)
            ElevatedButton(
              onPressed: () => Get.find<AuthController>().logout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Logout",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 10),

            // ❌ Cancel button (grey)
            OutlinedButton(
              onPressed: () {
                Get.back(); // close bottom sheet
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Cancel",
                style: TextStyle(
                    color: Colors.black87, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Feature grid (small icons)
  final features = <FeatureItem>[
    FeatureItem(key: 'jobs', title: 'Find Jobs', icon: Icons.work_rounded),
    FeatureItem(key: 'quizzes', title: 'Quizzes', icon: Icons.quiz_rounded),
    FeatureItem(
        key: 'resume',
        title: 'Resume Builder',
        icon: Icons.description_rounded),
    FeatureItem(
        key: 'interview', title: 'Interview Pre', icon: Icons.mic_rounded),
    FeatureItem(
        key: 'tips', title: 'Daily Tips', icon: Icons.tips_and_updates_rounded),
    FeatureItem(
        key: 'resumefeedback',
        title: 'Resume Analyics',
        icon: Icons.plagiarism_rounded),
    FeatureItem(key: 'roadmap', title: 'Career Roadmap', icon: Icons.map),
    FeatureItem(
        key: 'coverletter',
        title: 'Cover Letter',
        icon: Icons.description_rounded),
    // 🔥 Newly added
    FeatureItem(
        key: 'mockup',
        title: 'Interview Mockup',
        icon: Icons.video_call_rounded),
    FeatureItem(
        key: 'skills', title: 'Skill Courses', icon: Icons.school_rounded),
  ];

  void onFeatureTap(FeatureItem f) {
    switch (f.key) {
      case 'jobs':
        Get.to(() => JobMatchScreen());
        break;
      case 'quizzes':
        Get.to(() => QuizScreen());
        break;
      case 'resume':
        Get.to(() => ResumeScreen());
        break;
      case 'interview':
        Get.to(() => InterviewPreparationScreen());
        break;
      case 'tips':
        Get.to(() => DailyTipsScreen());
        break;
      case 'resumefeedback':
        Get.to(() => ResumeAnalysisScreen());
        break;
      case 'roadmap':
        Get.to(() => CareerRoadmapScreen());
        break;
      case 'coverletter':
        Get.to(() => CoverLetterGeneratorScreen());
        break;
      case 'mockup':
        Get.to(() => MockInterviewScreen());
        break;
      case 'skills':
        Get.to(() => SkillCoursesScreen());
        break;
      default:
        Get.snackbar('Coming soon', '${f.title} is in development');
    }
  }

  // ── Sections
  final tipsState = SectionState<TipItem>();
  final coursesState = SectionState<CourseItem>();
  final jobsState = SectionState<JobItem>();

  // UI flags
  final isRefreshing = false.obs;

  // Skeleton sizes (UI will render placeholders accordingly)
  int get skeletonTips => 3;
  int get skeletonCourses => 4;
  int get skeletonJobs => 5;

  // ───────────────────────────────────────────────────────────────
  // Data fetching (dummy for now)
  // ───────────────────────────────────────────────────────────────
  Future<void> fetchAll({bool simulateError = false}) async {
    await Future.wait([
      fetchTips(simulateError: simulateError),
      fetchCourses(page: 1, simulateError: simulateError),
      fetchJobs(page: 1, simulateError: simulateError),
    ]);
  }

  Future<void> refreshAll() async {
    isRefreshing.value = true;
    try {
      tipsState.reset();
      coursesState.reset();
      jobsState.reset();
      await fetchAll();
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> fetchTips(
      {bool simulateError = false, TipCategory? category}) async {
    tipsState.setLoading();
    try {
      // Call your backend
      final tips = await _tipsApi.fetchAll(category: category);

      if (tips.isEmpty) {
        tipsState.setEmpty();
        return;
      }

      // Map backend Tip -> UI TipItem
      final now = DateTime.now();
      final items = tips
          .map((t) => TipItem(
                id: t.id,
                title: tipCategoryLabel(
                    t.category), // use category as the card title
                body: t.text, // the actual tip text
                date: now, // backend Tip has no date; stamp now
              ))
          .toList();

      tipsState.setData(items);
    } catch (e) {
      tipsState.setError('Failed to load daily tips.');
    }
  }

  Future<void> fetchCourses({int page = 1, bool simulateError = false}) async {
    if (page == 1) coursesState.setLoading();

    try {
      // Optional failure hook for testing
      if (simulateError && page == 1) {
        coursesState.setError('Unable to load recommendations.');
        return;
      }

      // 🔹 Ask API for the page directly (server-side pagination)
      final result = await _coursesApi.fetch(
        // add filters here if you have them in this screen
        // q: '', skill: null, platform: null,
        // level: '', minRating: null, onlyFree: false,
        sortBy: 'popularity', // or 'rating' / 'newest' etc.
        page: page,
        limit: _coursesPageSize,
      );

      // (Optional) keep a small cache of the first page for instant reloads
      if (page == 1) {
        _coursesCache
          ..clear()
          ..addAll(result.items);
      }

      // map API Course -> UI CourseItem
      final list = result.items
          .map((c) => CourseItem(
                id: c.id,
                title: c.title,
                provider: c.platform,
                level: courseLevelLabel(c.level),
                durationMinutes: c.durationHrs * 60,
                rating: c.rating,
                thumb: (c.thumbnail != null && c.thumbnail!.isNotEmpty)
                    ? c.thumbnail!
                    : _fallbackCourseThumb, // ✅ fallback thumbnail
                link: c.url,
              ))
          .toList();

      // push to UI
      if (page == 1) {
        if (list.isEmpty) {
          coursesState.setEmpty();
        } else {
          coursesState.setData(list, append: false);
        }
      } else {
        coursesState.setData(list, append: true);
      }

      // update paging flags from server response
      coursesState.page = result.page;
      coursesState.hasMore = result.hasMore;
    } catch (e) {
      coursesState.setError('Unable to load recommendations.');
    }
  }

  Future<void> fetchJobs({int page = 1, bool simulateError = false}) async {
    if (page == 1) jobsState.setLoading();

    try {
      if (simulateError && page == 1) {
        jobsState.setError('Could not load jobs.');
        return;
      }

      // 🔁 Home UI is 1-based; backend is 0-based -> translate
      final apiPage = page - 1;

      final jobPage = await _jobRepo.fetchJobs(
        page: apiPage,
        pageSize: _jobsPageSize,
        // Optionally pass filters later: roleKey, query, location, types, modes, includeTags
      );

      if (jobPage.items.isEmpty && page == 1) {
        jobsState.setEmpty();
        return;
      }

      // Map API Job -> UI JobItem
      final mapped = jobPage.items.map((j) {
        // type chip (keep short). If you ever want to show work mode too:
        // final typeText = '${jobTypeLabel(j.type)} • ${workModeLabel(j.mode)}';
        final typeText = jobTypeLabel(j.type);

        // salary fallback
        final salaryText = (j.salary.isNotEmpty) ? j.salary : 'Competitive';

        // link fallback
        final link = j.applyUrl ??
            'https://www.linkedin.com/jobs/search/?keywords=${Uri.encodeComponent(j.title)}';

        return JobItem(
          id: j.id,
          title: j.title,
          company: j.company,
          location: j.location, // e.g., "Remote" or "Karachi, PK"
          type: typeText,
          salary: salaryText,
          postedAt: j.createdAt, // your UI shows “x days ago”
          tags: j.tags,
          link: link,
        );
      }).toList();

      if (page == 1) {
        jobsState.setData(mapped, append: false);
      } else {
        jobsState.setData(mapped, append: true);
      }

      jobsState.page = page;
      jobsState.hasMore = jobPage.hasMore;
    } catch (e) {
      jobsState.setError('Could not load jobs.');
    }
  }

  // ── Actions
  void toggleSaveCourse(String id) {
    final idx = coursesState.items.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      coursesState.items[idx].saved.toggle();
    }
  }

  void toggleSaveJob(String id) {
    final idx = jobsState.items.indexWhere((j) => j.id == id);
    if (idx >= 0) {
      jobsState.items[idx].saved.toggle();
    }
  }

  Future<void> loadMoreCourses() async {
    if (!coursesState.hasMore ||
        coursesState.status.value == SectionStatus.loading) {
      return;
    }
    await fetchCourses(page: coursesState.page + 1);
  }

  Future<void> loadMoreJobs() async {
    if (!jobsState.hasMore || jobsState.status.value == SectionStatus.loading) {
      return;
    }
    await fetchJobs(page: jobsState.page + 1);
  }

  // Pull-to-refresh hook for RefreshIndicator
  Future<void> onRefresh() => refreshAll();

  // View All handlers (navigate to full lists later)
  void onViewAllTips() {
    Get.to(DailyTipsScreen());
  }

  void onViewAllCourses() {
    Get.to(SkillCoursesScreen());
  }

  void onViewAllJobs() {
    Get.to(JobMatchScreen());
  }

  // ── Lifecycle
  @override
  void onInit() {
    super.onInit();
    _tipsApi = TipsApi(ApiClient());
    _coursesApi = SkillCoursesApi(ApiClient());
    _jobRepo = ApiJobRepository(ApiClient());
    // Could be set from auth profile:
    _fetchUserHeader();
    _authSub = _authRepo.authStateChanges().listen((_) => _fetchUserHeader());
    avatarInitials.value = _initialsFrom(userName.value);
    fetchAll();
  }

  Future<void> _fetchUserHeader() async {
    final uid = _authRepo.currentUser?.uid;
    if (uid == null) {
      // not logged in -> clear header
      userName.value = 'Guest';
      avatarInitials.value = 'G';
      email.value = '';
      phone.value = '';
      avatarUrl.value = '';
      profile.value = null;
      return;
    }

    isLoading.value = true;
    try {
      final p = await _authRepo.getUserProfile(uid);
      if (p != null) {
        profile.value = p;
        userName.value = p.name;
        email.value = p.email;
        phone.value = p.phone ?? '';
        avatarUrl.value = p.photoUrl ?? '';

        // initials from name
        final parts = p.name
            .trim()
            .split(RegExp(r'\s+'))
            .where((s) => s.isNotEmpty)
            .toList();
        if (parts.isEmpty) {
          avatarInitials.value = 'U';
        } else if (parts.length == 1) {
          avatarInitials.value =
              parts.first.characters.take(1).toString().toUpperCase();
        } else {
          final a = parts.first.characters.take(1).toString().toUpperCase();
          final b = parts.last.characters.take(1).toString().toUpperCase();
          avatarInitials.value = '$a$b';
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }

  String _initialsFrom(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return (parts.first.characters.take(1).toString() +
            parts.last.characters.take(1).toString())
        .toUpperCase();
  }
}
