// mock_interview_controller.dart
import 'dart:math';
import 'package:get/get.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/data/mock_interview_api.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models
/// ─────────────────────────────────────────────────────────────────────────

enum QDifficulty { easy, medium, hard }

String qDifficultyLabel(QDifficulty d) {
  switch (d) {
    case QDifficulty.easy:
      return 'Easy';
    case QDifficulty.medium:
      return 'Medium';
    case QDifficulty.hard:
      return 'Hard';
  }
}

class MIQuestion {
  final String id;
  final String prompt;
  final QDifficulty difficulty;
  final List<String> hints; // short nudges (STAR, quantify, impact…)
  final List<String> keywords; // role/domain keywords that should appear
  final String? sample; // optional high-level outline

  const MIQuestion({
    required this.id,
    required this.prompt,
    this.difficulty = QDifficulty.medium,
    this.hints = const [],
    this.keywords = const [],
    this.sample,
  });
}

class MIRole {
  final String key; // e.g. 'se', 'ux', ...
  final String label; // e.g. 'Software Engineer'
  final List<MIQuestion> bank;
  final List<String> mustKeywords; // generic role keywords to reward
  final List<String> softSkills; // communication, ownership, etc.

  const MIRole({
    required this.key,
    required this.label,
    required this.bank,
    this.mustKeywords = const [],
    this.softSkills = const [],
  });

  MIRole copyWith({List<MIQuestion>? bank}) => MIRole(
        key: key,
        label: label,
        bank: bank ?? this.bank,
        mustKeywords: mustKeywords,
        softSkills: softSkills,
      );
}

class MIAnalysis {
  final int score; // 0..100
  final Map<String, double> rubric; // structure, relevance, clarity, impact
  final List<String> positives;
  final List<String> improvements;
  final List<String> flags;

  const MIAnalysis({
    required this.score,
    required this.rubric,
    required this.positives,
    required this.improvements,
    required this.flags,
  });
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class MockInterviewController extends GetxController {
  // API (NEW)
  final _api = MockInterviewApi(ApiClient());

  final RxBool isLoadingQuestions = false.obs;
  final RxnString loadError = RxnString(null);
  final Rxn<MiEvaluationDto> serverEvaluation = Rxn<MiEvaluationDto>();
  final RxBool isEvaluating = false.obs;

  // CHANGE: RxList so Obx can react to it
  final RxList<MIRole> roles = <MIRole>[].obs;

  final RxnString roleKey = RxnString(null);
  final RxInt currentIndex = 0.obs;

  final RxMap<String, String> answers = <String, String>{}.obs;
  final RxMap<String, MIAnalysis> analyses = <String, MIAnalysis>{}.obs;

  final RxBool isFinished = false.obs;
  final RxBool isSubmitting = false.obs;

  /// For simple timing/metrics
  DateTime? questionStart;

  // Derived
  List<MIQuestion> get _questionsForRole {
    final k = roleKey.value;
    if (k == null) return [];
    final i = roles.indexWhere((r) => r.key == k);
    return i == -1 ? [] : roles[i].bank;
  }

  MIRole? get selectedRole {
    final k = roleKey.value;
    if (k == null) return null;
    final i = roles.indexWhere((r) => r.key == k);
    return i == -1 ? null : roles[i];
  }

  MIQuestion? get currentQuestion {
    final qs = _questionsForRole;
    if (qs.isEmpty) return null;
    final idx = currentIndex.value.clamp(0, qs.length - 1);
    return qs[idx];
  }

  double get progress {
    final total = _questionsForRole.length;
    if (total == 0) return 0;
    return analyses.length / total;
  }

  String get nextButtonLabel =>
      currentIndex.value >= _questionsForRole.length - 1 ? 'Finish' : 'Next';

  // ───────────────────────────────────────────────────────────────────────
  // Actions
  // ───────────────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _bootstrap(); // async init
  }

  Future<void> _bootstrap() async {
    try {
      // 1) fetch topics
      final keys = await _api.fetchTopicKeys();

      // 2) build roles from server, or fallback to a minimal set if empty
      if (keys.isNotEmpty) {
        roles.assignAll(
          keys.map((k) => MIRole(key: k, label: _pretty(k), bank: const [])),
        );
      } else {
        roles.assignAll(_fallbackRoles());
      }

      // 3) select first and load filtered questions
      if (roles.isNotEmpty) {
        roleKey.value = roles.first.key;
        await _loadQuestionsForCurrentRole(); // no count => all for that topic
      }
    } catch (e) {
      loadError.value = e.toString();
      roles.assignAll(_fallbackRoles()); // still show something
      if (roles.isNotEmpty) {
        roleKey.value = roles.first.key;
        await _loadQuestionsForCurrentRole();
      }
    }
  }

  List<MIRole> _fallbackRoles() => const [
        MIRole(key: 'general', label: 'General', bank: []),
        MIRole(key: 'flutter', label: 'Flutter', bank: []),
        MIRole(key: 'python', label: 'Python', bank: []),
        MIRole(key: 'qa', label: 'QA', bank: []),
        MIRole(key: 'devops', label: 'DevOps', bank: []),
        MIRole(key: 'backend', label: 'Backend', bank: []),
        MIRole(key: 'frontend', label: 'Frontend', bank: []),
        MIRole(key: 'mobile', label: 'Mobile', bank: []),
        MIRole(key: 'data', label: 'Data', bank: []),
        MIRole(key: 'ml', label: 'ML', bank: []),
        MIRole(key: 'system_design', label: 'System Design', bank: []),
        MIRole(key: 'uiux', label: 'UI/UX', bank: []),
        MIRole(key: 'product', label: 'Product', bank: []),
        MIRole(key: 'marketing', label: 'Marketing', bank: []),
        MIRole(key: 'sales', label: 'Sales', bank: []),
        MIRole(key: 'hr', label: 'HR', bank: []),
        MIRole(key: 'operations', label: 'Operations', bank: []),
        MIRole(key: 'security', label: 'Security', bank: []),
        MIRole(key: 'cloud', label: 'Cloud', bank: []),
        MIRole(key: 'database', label: 'Database', bank: []),
      ];

  void selectRole(String key) {
    roleKey.value = key;
    restartInterview();
    _loadQuestionsForCurrentRole();
  }

  Future<void> _loadQuestionsForCurrentRole({int? count}) async {
    final role = selectedRole;
    if (role == null) return;
    isLoadingQuestions.value = true;
    loadError.value = null;
    try {
      // Use the role key as topic filter (e.g., 'marketing')
      final primary =
          await _api.fetchQuestions(topicKey: role.key, count: count);

      final mapped = primary
          .map((q) => MIQuestion(
                id: q.id,
                prompt: q.text,
                difficulty: _mapLevel(q.level),
              ))
          .toList();

      final idx = roles.indexWhere((r) => r.key == role.key);
      if (idx >= 0) {
        roles[idx] = roles[idx].copyWith(bank: mapped);
        roles.refresh();
        currentIndex.value = 0;
        answers.clear();
        analyses.clear();
        isFinished.value = false;
        questionStart = DateTime.now();
      }
    } catch (e) {
      loadError.value = e.toString();
    } finally {
      isLoadingQuestions.value = false;
    }
  }

  void restartInterview() {
    currentIndex.value = 0;
    answers.clear();
    analyses.clear();
    isFinished.value = false;
    questionStart = DateTime.now();
    serverEvaluation.value = null;
  }

  void previousQuestion() {
    if (currentIndex.value > 0) {
      currentIndex.value -= 1;
      questionStart = DateTime.now();
    }
  }

  /// Submits the user's answer for current question, runs local analysis,
  /// advances to next or finishes. On finish, triggers server evaluation.
  Future<MIAnalysis?> submitAnswer(String text) async {
    final q = currentQuestion;
    if (q == null) return null;

    isSubmitting.value = true;
    try {
      final analysis = _analyzeAnswer(text, q, selectedRole);
      answers[q.id] = text.trim();
      analyses[q.id] = analysis;

      // advance
      final last = currentIndex.value >= _questionsForRole.length - 1;
      if (last) {
        isFinished.value = true;
        isEvaluating.value = true; // NEW
        try {
          await _evaluateAllOnServer();
        } finally {
          isEvaluating.value = false; // NEW
        }
      } else {
        currentIndex.value += 1;
        questionStart = DateTime.now();
      }
      return analysis;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Optional: can be bound to a "Get Final Review" button as well.
  Future<void> _evaluateAllOnServer() async {
    final role = selectedRole;
    if (role == null || role.bank.isEmpty || answers.isEmpty) return;

    final topic = role.key; // ✅ send real topic key
    final payload = role.bank
        .where((q) => answers.containsKey(q.id))
        .map((q) => MiAnswerDto(questionId: q.id, answer: answers[q.id]!))
        .toList();

    try {
      final eval = await _api.submit(
        topicKey: topic,
        candidate: const MiCandidateDto(),
        answers: payload,
      );
      serverEvaluation.value = eval;

      for (final fb in eval.questions) {
        final existing = analyses[fb.id];
        final s100 = (fb.score.clamp(1, 5) / 5.0 * 100).round();
        analyses[fb.id] = MIAnalysis(
          score: s100,
          rubric: existing?.rubric ??
              {
                'structure': 0.25,
                'relevance': 0.25,
                'clarity': 0.25,
                'impact': 0.25,
              },
          positives: fb.strengths,
          improvements: fb.improvements,
          flags: existing?.flags ?? [],
        );
      }
    } catch (_) {
      // ignore server fail; keep local analyses
    }
  }

  /// Jump to a specific index (e.g., from a review sheet)
  void jumpTo(int index) {
    final max = _questionsForRole.length;
    if (index >= 0 && index < max) {
      currentIndex.value = index;
      questionStart = DateTime.now();
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // Heuristic analysis (kept for instant per-question feedback)
  // ───────────────────────────────────────────────────────────────────────

  MIAnalysis _analyzeAnswer(
    String raw,
    MIQuestion q, [
    MIRole? role,
  ]) {
    final text = raw.trim();
    final lower = text.toLowerCase();
    final words = _wordCount(text);

    // Baseline rubric
    double structure = 0.5; // STAR, flow
    double relevance = 0.5; // mentions of role/topic keywords
    double clarity = 0.5; // sentence length, filler words
    double impact = 0.5; // numbers, outcomes

    // 1) STAR structure
    final starHits = [
      'situation',
      'task',
      'action',
      'result',
      'impact',
      'outcome'
    ].where((w) => lower.contains(w)).length;
    if (starHits >= 3) {
      structure += .35;
    } else if (starHits >= 1) structure += .2;

    // 2) Ideal length 90–220 words
    if (words >= 90 && words <= 220) {
      clarity += .25;
    } else if (words >= 60 && words < 90)
      clarity += .15;
    else if (words > 220 && words <= 320)
      clarity += .1;
    else
      clarity -= .1;

    // 3) Quantification
    final hasNumbers = RegExp(r'(\d+%?|\d+k|\d+m)').hasMatch(lower);
    final impactVerbs = ['increased', 'reduced', 'saved', 'grew', 'improved'];
    final impactVerbsHit = impactVerbs.where((v) => lower.contains(v)).length;
    if (hasNumbers) impact += .25;
    if (impactVerbsHit >= 1) impact += .15;

    // 4) Role/Question keyword relevance
    final roleKeys = (role?.mustKeywords ?? []) + q.keywords;
    final roleHits =
        roleKeys.where((k) => lower.contains(k.toLowerCase())).length;
    if (roleHits >= 4) {
      relevance += .35;
    } else if (roleHits >= 2)
      relevance += .25;
    else if (roleHits >= 1) relevance += .1;

    // 5) Filler penalty
    final fillers = ['kind of', 'sort of', 'maybe', 'i think', 'like,'];
    final fillerHits = fillers.where((f) => lower.contains(f)).length;
    if (fillerHits >= 2) clarity -= .15;

    // Normalize rubric (0..1)
    structure = structure.clamp(0.0, 1.0);
    relevance = relevance.clamp(0.0, 1.0);
    clarity = clarity.clamp(0.0, 1.0);
    impact = impact.clamp(0.0, 1.0);

    // Score weighting
    final score =
        (structure * 0.3 + relevance * 0.3 + clarity * 0.2 + impact * 0.2) *
            100;

    // Positives & Improvements
    final positives = <String>[];
    final improvements = <String>[];
    final flags = <String>[];

    if (starHits >= 3) {
      positives.add('Clear STAR structure.');
    } else {
      improvements.add('Use STAR: Situation, Task, Action, Result.');
    }

    if (hasNumbers) {
      positives.add('Good quantification of impact.');
    } else {
      improvements.add('Quantify outcomes with numbers or % when possible.');
    }

    if (roleHits >= 2) {
      positives.add('Relevant role/domain keywords used.');
    } else {
      improvements.add(
          'Include role-specific keywords (e.g., ${roleKeys.take(4).join(', ')}).');
    }

    if (words < 90) {
      improvements.add('Answer is short. Add detail (90–220 words ideal).');
    }
    if (words > 220) {
      improvements.add('Answer is long. Tighten to the essentials.');
    }

    if (fillerHits >= 2) {
      flags.add('Contains filler phrases. Aim for confident, concise wording.');
    }

    // Soft skills
    final softHits = (role?.softSkills ?? [])
        .where((s) => lower.contains(s.toLowerCase()))
        .length;
    if (softHits >= 1) {
      positives.add('Highlights soft skills (e.g., collaboration/ownership).');
    } else {
      improvements.add(
          'Mention soft skills like collaboration, ownership, or communication.');
    }

    return MIAnalysis(
      score: score.round().clamp(0, 100),
      rubric: {
        'structure': double.parse(structure.toStringAsFixed(2)),
        'relevance': double.parse(relevance.toStringAsFixed(2)),
        'clarity': double.parse(clarity.toStringAsFixed(2)),
        'impact': double.parse(impact.toStringAsFixed(2)),
      },
      positives: positives,
      improvements: improvements,
      flags: flags,
    );
  }

  // ───────────────────────────────────────────────────────────────────────
  // Helpers
  // ───────────────────────────────────────────────────────────────────────

  int _wordCount(String s) =>
      s.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).length;

  /// Randomize order if you want a fresh set (optional to call from UI)
  void shuffleQuestions() {
    final r = Random();
    final role = selectedRole;
    if (role == null) return;
    final shuffled = [...role.bank]..shuffle(r);
    final idx = roles.indexWhere((x) => x.key == role.key);
    roles[idx] = roles[idx].copyWith(bank: shuffled);
    restartInterview();
  }

  /// Quick suggestion generator without submitting (for live typing, optional)
  MIAnalysis dryRun(String text) =>
      _analyzeAnswer(text, currentQuestion ?? _fallbackQ(), selectedRole);

  MIQuestion _fallbackQ() => const MIQuestion(id: 'na', prompt: '—');

  String _pretty(String k) => k
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
      .join(' ');

  QDifficulty _mapLevel(String? lvl) {
    switch ((lvl ?? '').toLowerCase()) {
      case 'easy':
        return QDifficulty.easy;
      case 'hard':
        return QDifficulty.hard;
      default:
        return QDifficulty.medium;
    }
  }
}
