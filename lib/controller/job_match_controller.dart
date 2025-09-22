// lib/controller/job_match_controller.dart
import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/api_routes.dart';
import '../helper_functions/snackbar_helper.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models & Enums
/// ─────────────────────────────────────────────────────────────────────────
enum JobType { fulltime, parttime, contract, internship }

enum WorkMode { remote, onsite, hybrid }

String jobTypeLabel(JobType t) {
  switch (t) {
    case JobType.fulltime:
      return 'Full-time';
    case JobType.parttime:
      return 'Part-time';
    case JobType.contract:
      return 'Contract';
    case JobType.internship:
      return 'Internship';
  }
}

String workModeLabel(WorkMode m) {
  switch (m) {
    case WorkMode.remote:
      return 'Remote';
    case WorkMode.onsite:
      return 'On-site';
    case WorkMode.hybrid:
      return 'Hybrid';
  }
}

JobType _jobTypeFrom(dynamic v) {
  if (v is String) {
    try {
      return JobType.values.byName(v);
    } catch (_) {}
  }
  if (v is num) {
    final i = v.toInt().clamp(0, JobType.values.length - 1);
    return JobType.values[i];
  }
  return JobType.fulltime;
}

WorkMode _workModeFrom(dynamic v) {
  if (v is String) {
    try {
      return WorkMode.values.byName(v);
    } catch (_) {}
  }
  if (v is num) {
    final i = v.toInt().clamp(0, WorkMode.values.length - 1);
    return WorkMode.values[i];
  }
  return WorkMode.remote;
}

class Job {
  final String id;
  final String title;
  final String company;
  final String location; // City, Country or "Remote"
  final String salary; // e.g., "$60k–$80k"
  final List<String> tags;
  final String? logoUrl;
  final JobType type;
  final WorkMode mode;
  final String roleKey; // normalized role (e.g., "frontend", "backend")
  final String description;
  final DateTime createdAt;
  final int matchScore; // 0–100
  final String? applyUrl;
  final String source; // e.g., "Indeed", "Company site"

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.salary,
    required this.tags,
    required this.type,
    required this.mode,
    required this.roleKey,
    required this.description,
    required this.createdAt,
    required this.matchScore,
    required this.source,
    this.logoUrl,
    this.applyUrl,
  });

  factory Job.fromJson(Map<String, dynamic> j) => Job(
        id: j['id']?.toString() ?? '',
        title: (j['title'] ?? '').toString(),
        company: (j['company'] ?? '').toString(),
        location: (j['location'] ?? '').toString(),
        salary: (j['salary'] ?? '').toString(),
        tags: List<String>.from((j['tags'] as List?) ?? const []),
        logoUrl: j['logoUrl'] as String?,
        type: _jobTypeFrom(j['type']),
        mode: _workModeFrom(j['mode']),
        roleKey: (j['roleKey'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()) ??
            DateTime.now(),
        matchScore:
            (j['matchScore'] is num) ? (j['matchScore'] as num).toInt() : 70,
        source: (j['source'] ?? 'Company site').toString(),
        applyUrl: j['applyUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'company': company,
        'location': location,
        'salary': salary,
        'tags': tags,
        'logoUrl': logoUrl,
        'type': type.name,
        'mode': mode.name,
        'roleKey': roleKey,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'matchScore': matchScore,
        'source': source,
        'applyUrl': applyUrl,
      };
}

class JobPage {
  final List<Job> items;
  final bool hasMore;
  JobPage(this.items, this.hasMore);
}

/// ─────────────────────────────────────────────────────────────────────────
/// Repository (real API)
/// Expected backend: GET /api/v1/jobs
/// Query params used here: page, pageSize, roleKey, query, location,
/// types (csv), modes (csv), tags (csv)
/// Response shape supported:
/// 1) { ok, data: { items: [...], hasMore: bool } }
/// 2) { ok, data: [...] }  // fallback
/// ─────────────────────────────────────────────────────────────────────────
abstract class JobRepository {
  Future<JobPage> fetchJobs({
    required int page,
    required int pageSize,
    String? roleKey,
    String? query,
    String? location,
    Set<JobType>? types,
    Set<WorkMode>? modes,
    List<String>? includeTags,
  });
}

class ApiJobRepository implements JobRepository {
  final ApiClient _c;
  ApiJobRepository(this._c);

  @override
  Future<JobPage> fetchJobs({
    required int page,
    required int pageSize,
    String? roleKey,
    String? query,
    String? location,
    Set<JobType>? types,
    Set<WorkMode>? modes,
    List<String>? includeTags,
  }) async {
    final res = await _c.get(
      ApiRoutes.jobs, // <-- Add: static const String jobs = '/jobs';
      query: {
        'page': page,
        'pageSize': pageSize,
        if (roleKey != null && roleKey.trim().isNotEmpty) 'roleKey': roleKey,
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        if (types != null && types.isNotEmpty)
          'types': types.map((e) => e.name).join(','),
        if (modes != null && modes.isNotEmpty)
          'modes': modes.map((e) => e.name).join(','),
        if (includeTags != null && includeTags.isNotEmpty)
          'tags': includeTags.join(','),
      },
    );

    // Flexible parsing
    final data = res['data'];
    List itemsJson;
    bool hasMoreFlag = false;

    if (data is Map && data['items'] is List) {
      itemsJson = data['items'] as List;
      hasMoreFlag = (data['hasMore'] as bool?) ?? false;
    } else if (data is List) {
      itemsJson = data;
      // fallback: infer hasMore from page size
      hasMoreFlag = itemsJson.length == pageSize;
    } else {
      itemsJson = const [];
      hasMoreFlag = false;
    }

    final items = itemsJson
        .map((e) => Job.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return JobPage(items, hasMoreFlag);
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class JobMatchController extends GetxController {
  JobMatchController({JobRepository? repository})
      : _repo = repository ?? ApiJobRepository(ApiClient());

  static const _boxKeyBookmarks = 'jobs::bookmarks';
  static const _boxKeyApplied = 'jobs::applied';

  final JobRepository _repo;
  final _box = GetStorage();

  // Data
  final jobs = <Job>[].obs;

  // UI state
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final error = RxnString();

  // Pagination
  int _page = 0;
  final int _pageSize = 12;

  // Filters
  final roleKey = RxnString(); // e.g., "frontend"
  final query = ''.obs; // free text
  final location = ''.obs; // "Karachi", "Remote", etc.
  final typeFilter = <JobType>{}.obs; // allow multi-select
  final modeFilter = <WorkMode>{}.obs; // allow multi-select
  final includeTags = <String>[].obs; // e.g., ['Flutter', 'React']

  // Meta
  final bookmarks = <String>{}.obs; // job ids
  final applied = <String>{}.obs; // job ids
  final lastUpdated = Rxn<DateTime>();

  // Suggested roles for quick pills (UI helper)
  final suggestedRoles = const [
    {'key': 'frontend', 'label': 'Frontend'},
    {'key': 'backend', 'label': 'Backend'},
    {'key': 'mobile', 'label': 'Mobile'},
    {'key': 'data-analyst', 'label': 'Data'},
    {'key': 'uiux', 'label': 'UI/UX'},
    {'key': 'product-manager', 'label': 'Product'},
    {'key': 'devops', 'label': 'DevOps'},
    {'key': 'cybersecurity', 'label': 'Security'},
    {'key': 'marketing', 'label': 'Marketing'},
    {'key': 'finance', 'label': 'Finance'},
    {'key': 'hr', 'label': 'HR'},
  ];

  @override
  void onInit() {
    super.onInit();
    _restoreLocalSets();
    fetchJobs(reset: true);

    // Auto-refresh when any filter changes (debounced)
    everAll(
      [roleKey, query, location, typeFilter, modeFilter, includeTags],
      (_) => _debouncedFetch(),
    );
  }

  Timer? _debounce;
  void _debouncedFetch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      fetchJobs(reset: true);
    });
  }

  /// ───────────────────────────────────────────────────────────────────────
  /// API Ops
  /// ───────────────────────────────────────────────────────────────────────
  Future<void> fetchJobs({bool reset = false}) async {
    if (reset) {
      _page = 0;
      hasMore.value = true;
      error.value = null;
      if (!isRefreshing.value) isLoading.value = true;
    } else {
      if (!hasMore.value || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    try {
      final page = await _repo.fetchJobs(
        page: _page,
        pageSize: _pageSize,
        roleKey: roleKey.value,
        query: query.value.trim().isEmpty ? null : query.value.trim(),
        location: location.value.trim().isEmpty ? null : location.value.trim(),
        types: typeFilter.isEmpty ? null : typeFilter.toSet(),
        modes: modeFilter.isEmpty ? null : modeFilter.toSet(),
        includeTags: includeTags.isEmpty ? null : includeTags.toList(),
      );

      if (reset) {
        jobs.assignAll(page.items);
      } else {
        jobs.addAll(page.items);
      }

      hasMore.value = page.hasMore;
      if (page.hasMore) _page += 1;
      lastUpdated.value = DateTime.now();
    } catch (e) {
      error.value = 'Failed to load jobs';
      SnackbarHelper.error('Failed', 'Could not load jobs.');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshJobs() async {
    isRefreshing.value = true;
    await fetchJobs(reset: true);
  }

  Future<void> loadMore() => fetchJobs(reset: false);

  /// ───────────────────────────────────────────────────────────────────────
  /// Filters API
  /// ───────────────────────────────────────────────────────────────────────
  void setRole(String? key) => roleKey.value = key;
  void setQuery(String v) => query.value = v;
  void setLocation(String v) => location.value = v;

  void toggleType(JobType t) {
    if (typeFilter.contains(t)) {
      typeFilter.remove(t);
    } else {
      typeFilter.add(t);
    }
  }

  void toggleMode(WorkMode m) {
    if (modeFilter.contains(m)) {
      modeFilter.remove(m);
    } else {
      modeFilter.add(m);
    }
  }

  void setTags(List<String> tags) => includeTags.assignAll(tags);

  void clearAllFilters() {
    roleKey.value = null;
    query.value = '';
    location.value = '';
    typeFilter.clear();
    modeFilter.clear();
    includeTags.clear();
  }

  /// ───────────────────────────────────────────────────────────────────────
  /// Actions: bookmark/apply
  /// ───────────────────────────────────────────────────────────────────────
  void toggleBookmark(String jobId) {
    if (bookmarks.contains(jobId)) {
      bookmarks.remove(jobId);
      SnackbarHelper.info('Removed', 'Removed from saved jobs.');
    } else {
      bookmarks.add(jobId);
      SnackbarHelper.success('Saved', 'Job saved to your list.');
    }
    _persistLocalSets();
  }

  void markApplied(String jobId) {
    if (applied.contains(jobId)) {
      SnackbarHelper.info(
          'Already applied', 'You already marked this as applied.');
      return;
    }
    applied.add(jobId);
    _persistLocalSets();
    SnackbarHelper.success('Applied', 'Application noted.');
  }

  Future<void> openLink(link) async {
    final Uri url = Uri.parse(link);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  /// ───────────────────────────────────────────────────────────────────────
  /// Local persistence (bookmarks / applied)
  /// ───────────────────────────────────────────────────────────────────────
  void _persistLocalSets() {
    _box.write(_boxKeyBookmarks, bookmarks.toList(growable: false));
    _box.write(_boxKeyApplied, applied.toList(growable: false));
  }

  void _restoreLocalSets() {
    final b = _box.read<List>(_boxKeyBookmarks);
    final a = _box.read<List>(_boxKeyApplied);
    if (b != null) bookmarks.addAll(b.map((e) => e.toString()));
    if (a != null) applied.addAll(a.map((e) => e.toString()));
  }
}
