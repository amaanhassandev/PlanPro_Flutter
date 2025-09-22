import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/data/career_api.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Enums & Models
/// ─────────────────────────────────────────────────────────────────────────

enum Difficulty { beginner, intermediate, advanced, expert }

enum StepType { core, optional, project, certification }

String difficultyLabel(Difficulty d) {
  switch (d) {
    case Difficulty.beginner:
      return 'Beginner';
    case Difficulty.intermediate:
      return 'Intermediate';
    case Difficulty.advanced:
      return 'Advanced';
    case Difficulty.expert:
      return 'Expert';
  }
}

String stepTypeLabel(StepType t) {
  switch (t) {
    case StepType.core:
      return 'Core';
    case StepType.optional:
      return 'Optional';
    case StepType.project:
      return 'Project';
    case StepType.certification:
      return 'Certification';
  }
}

Difficulty difficultyFrom(String? s) {
  try {
    return Difficulty.values.byName((s ?? 'beginner'));
  } catch (_) {
    return Difficulty.beginner;
  }
}

StepType stepTypeFrom(String? s) {
  try {
    return StepType.values.byName((s ?? 'core'));
  } catch (_) {
    return StepType.core;
  }
}

class ResourceLink {
  final String title;
  final String url;
  final String? provider;
  final IconData? icon;

  const ResourceLink(
      {required this.title, required this.url, this.provider, this.icon});

  factory ResourceLink.fromJson(Map<String, dynamic> j) {
    return ResourceLink(
      title: j['title'] as String,
      url: j['url'] as String,
      provider: j['provider'] as String?,
      icon: null, // optionally map j['icon'] string -> IconData if you want
    );
  }
}

class RoadmapStep {
  final String id;
  final String title;
  final String description;
  final StepType type;
  final Difficulty difficulty;
  final int estimatedHours;
  final List<String> prerequisites;
  final List<ResourceLink> resources;
  final RxBool done = false.obs;

  RoadmapStep({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.difficulty,
    required this.estimatedHours,
    this.prerequisites = const [],
    this.resources = const [],
  });

  factory RoadmapStep.fromJson(Map<String, dynamic> j) {
    return RoadmapStep(
      id: j['id'] as String,
      title: j['title'] as String,
      description: (j['description'] as String?) ?? '',
      type: stepTypeFrom(j['type'] as String?),
      difficulty: difficultyFrom(j['difficulty'] as String?),
      estimatedHours: (j['estimatedHours'] as num? ?? 0).toInt(),
      prerequisites:
          List<String>.from((j['prerequisites'] as List?) ?? const []),
      resources: ((j['resources'] as List?) ?? const [])
          .map(
              (e) => ResourceLink.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class RoadmapTrack {
  final String id;
  final String title;
  final String subtitle;
  final List<RoadmapStep> steps;

  RoadmapTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  factory RoadmapTrack.fromJson(Map<String, dynamic> j) {
    return RoadmapTrack(
      id: j['id'] as String,
      title: j['title'] as String,
      subtitle: (j['subtitle'] as String?) ?? '',
      steps: ((j['steps'] as List?) ?? const [])
          .map((e) => RoadmapStep.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  // ✅ computed helpers
  int get totalSteps => steps.length;
  int get completedSteps => steps.where((s) => s.done.value).length;
  int get totalHours => steps.fold<int>(0, (sum, s) => sum + s.estimatedHours);

  // ✅ the one your UI is using
  double get progress => totalSteps == 0 ? 0 : completedSteps / totalSteps;

  // ✅ used by controller.nextSuggestedStep
  RoadmapStep? firstIncomplete() {
    for (final s in steps) {
      if (!s.done.value) return s;
    }
    return null;
  }
}

class Career {
  final String id;
  final String title;
  final String category;
  final String summary;
  final List<String> skills;
  final List<String> tools;
  final List<RoadmapTrack> tracks;

  Career({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.skills,
    required this.tools,
    required this.tracks,
  });

  factory Career.fromJson(Map<String, dynamic> j) {
    return Career(
      id: j['id'] as String,
      title: j['title'] as String,
      category: (j['category'] as String?) ?? '',
      summary: (j['summary'] as String?) ?? '',
      skills: List<String>.from((j['skills'] as List?) ?? const []),
      tools: List<String>.from((j['tools'] as List?) ?? const []),
      tracks: ((j['tracks'] as List?) ?? const [])
          .map(
              (e) => RoadmapTrack.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  int get totalSteps => tracks.fold(0, (sum, t) => sum + t.totalSteps);
  int get completedSteps => tracks.fold(0, (sum, t) => sum + t.completedSteps);
  double get progress => totalSteps == 0 ? 0 : completedSteps / totalSteps;
  int get totalHours => tracks.fold(0, (sum, t) => sum + t.totalHours);
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────

class CareerRoadmapController extends GetxController {
  final _box = GetStorage();

  // Search & filters
  final RxString query = ''.obs;
  final RxSet<Difficulty> diffFilter = <Difficulty>{}.obs; // empty = all
  final RxSet<StepType> typeFilter = <StepType>{}.obs; // empty = all
  final RxBool showOnlyUndone = false.obs;

  // Careers & selection
  final RxList<Career> careers = <Career>[].obs;
  final Rxn<Career> selectedCareer = Rxn<Career>();
  final RxInt selectedTrackIndex = 0.obs;

  // Categories to help segment the list
  final RxList<String> categories = <String>[].obs;

  // Derived
  List<Career> get filteredCareers {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return careers;
    return careers.where((c) {
      final inTitle = c.title.toLowerCase().contains(q);
      final inSkills = c.skills.any((s) => s.toLowerCase().contains(q));
      final inTools = c.tools.any((t) => t.toLowerCase().contains(q));
      final inCat = c.category.toLowerCase().contains(q);
      return inTitle || inSkills || inTools || inCat;
    }).toList();
  }

  // Persisted step completion key
  String _stepKey(String careerId, String trackId, String stepId) =>
      'roadmap_done::$careerId::$trackId::$stepId';

  final isLoading = false.obs;

  late final CareerApi _api;

  // ── Lifecycle
  @override
  void onInit() {
    super.onInit();
    _api = CareerApi(ApiClient());
    _loadFromBackend();
  }

  Future<void> _loadFromBackend() async {
    isLoading.value = true;
    try {
      final list = await _api.fetchAll();
      if (list.isEmpty) {
        Get.snackbar('Roadmaps', 'No careers returned from server.');
        return;
      }
      careers.assignAll(list);

      // derive categories from payload
      final cats = careers
          .map((c) => c.category)
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
      categories.assignAll(cats);

      // restore persisted completion
      _restoreProgress();

      // default selection: 'frontend' if exists else first
      final fe = careers.firstWhereOrNull((c) => c.id == 'frontend');
      selectedCareer.value = fe ?? careers.first;
      selectedTrackIndex.value = 0;
    } catch (e) {
      Get.snackbar('Roadmaps', 'Failed to load careers: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Public API

  void selectCareerById(String id) {
    final found = careers.firstWhereOrNull((c) => c.id == id);
    selectedCareer.value = found;
    selectedTrackIndex.value = 0;
  }

  void selectTrack(int index) {
    if (selectedCareer.value == null) return;
    if (index < 0 || index >= selectedCareer.value!.tracks.length) return;
    selectedTrackIndex.value = index;
  }

  RoadmapTrack? get currentTrack {
    final c = selectedCareer.value;
    if (c == null) return null;
    final i = selectedTrackIndex.value;
    if (i < 0 || i >= c.tracks.length) return null;
    return c.tracks[i];
  }

  void toggleStepDone(String careerId, String trackId, String stepId) {
    final c = careers.firstWhereOrNull((e) => e.id == careerId);
    if (c == null) return;
    for (final t in c.tracks) {
      if (t.id != trackId) continue;
      final s = t.steps.firstWhereOrNull((x) => x.id == stepId);
      if (s == null) continue;
      s.done.toggle();
      // persist
      _box.write(_stepKey(careerId, trackId, stepId), s.done.value);
      update(['progress']); // for manual GetBuilder (optional)
      break;
    }
  }

  void markTrackComplete(String careerId, String trackId) {
    final c = careers.firstWhereOrNull((e) => e.id == careerId);
    if (c == null) return;
    final t = c.tracks.firstWhereOrNull((e) => e.id == trackId);
    if (t == null) return;
    for (final s in t.steps) {
      if (!s.done.value) {
        s.done.value = true;
        _box.write(_stepKey(careerId, trackId, s.id), true);
      }
    }
    update(['progress']);
  }

  void resetCareerProgress(String careerId) {
    final c = careers.firstWhereOrNull((e) => e.id == careerId);
    if (c == null) return;
    for (final t in c.tracks) {
      for (final s in t.steps) {
        s.done.value = false;
        _box.remove(_stepKey(careerId, t.id, s.id));
      }
    }
    update(['progress']);
  }

  /// Apply step-level filters
  List<RoadmapStep> applyStepFilters(List<RoadmapStep> input) {
    return input.where((s) {
      if (showOnlyUndone.value && s.done.value) return false;
      if (diffFilter.isNotEmpty && !diffFilter.contains(s.difficulty))
        return false;
      if (typeFilter.isNotEmpty && !typeFilter.contains(s.type)) return false;
      return true;
    }).toList();
  }

  /// Convenience getters for UI
  double get selectedCareerProgress => selectedCareer.value?.progress ?? 0;
  int get selectedCareerTotalHours => selectedCareer.value?.totalHours ?? 0;

  RoadmapStep? get nextSuggestedStep {
    final c = selectedCareer.value;
    if (c == null) return null;
    // Prefer earliest track's first incomplete step (respects ordering)
    for (final t in c.tracks) {
      final step = t.firstIncomplete();
      if (step != null) return step;
    }
    return null;
  }

  // ── Internals

  void _restoreProgress() {
    for (final c in careers) {
      for (final t in c.tracks) {
        for (final s in t.steps) {
          final key = _stepKey(c.id, t.id, s.id);
          final saved = _box.read(key);
          if (saved == true) s.done.value = true;
        }
      }
    }
  }
}
