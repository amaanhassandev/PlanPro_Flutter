// lib/controller/quiz_controller.dart
import 'dart:math';
import 'package:get/get.dart';
import '../helper_functions/api_client.dart';
import '../helper_functions/data/quiz_api.dart';
import '../helper_functions/snackbar_helper.dart';

/// High-level buckets we’ll score the user on.
enum QuizCategory {
  software, // SWE / Flutter / Frontend
  data, // Data Analyst / Scientist
  design, // UI/UX
  marketing, // Digital Marketing / Growth
  product, // Product / Biz
  operations, // Ops / HR / PMO
}

String categoryLabel(QuizCategory c) {
  switch (c) {
    case QuizCategory.software:
      return 'Software Engineering';
    case QuizCategory.data:
      return 'Data & Analytics';
    case QuizCategory.design:
      return 'UI/UX Design';
    case QuizCategory.marketing:
      return 'Marketing & Growth';
    case QuizCategory.product:
      return 'Product & Business';
    case QuizCategory.operations:
      return 'Operations & HR';
  }
}

/// A single quiz question with ordinal options (0..3 weight).
class QuizQuestion {
  final String id;
  final QuizCategory category;
  final String question;
  final List<String> options; // 4 options (0..3)
  int? answerIndex; // null until answered

  QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    this.answerIndex,
  });

  int get maxWeight => options.length - 1; // usually 3
  int get weight => (answerIndex ?? -1).clamp(0, maxWeight);
  bool get isAnswered => answerIndex != null;
}

/// Computed result bundle
class QuizResult {
  final Map<QuizCategory, double> percentByCat; // 0..100
  final List<MapEntry<QuizCategory, double>> topSorted; // desc by %
  final int totalAnswered;
  final int totalQuestions;

  QuizResult({
    required this.percentByCat,
    required this.topSorted,
    required this.totalAnswered,
    required this.totalQuestions,
  });
}

class QuizController extends GetxController {
  // ── Reactive State ──────────────────────────────────────────────────────
  final questions = <QuizQuestion>[].obs;
  final currentIndex = 0.obs;
  final selectedOption = (-1).obs; // for current question
  final isFinished = false.obs;

  // category raw scores & maxima
  final Map<QuizCategory, int> _score = {
    for (final c in QuizCategory.values) c: 0
  };
  final Map<QuizCategory, int> _maxScore = {
    for (final c in QuizCategory.values) c: 0
  };

  // final results (after finish)
  final result = Rxn<QuizResult>();

  // ── Derived ─────────────────────────────────────────────────────────────
  double get progress {
    if (questions.isEmpty) return 0;
    return (currentIndex.value + 1) / questions.length;
  }

  bool get canGoNext => selectedOption.value >= 0;

  late final QuizApi _quizApi;

  // ── Lifecycle ───────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _quizApi = QuizApi(ApiClient());
    _loadFromBackend();
  }

  final isLoading = false.obs;

  Future<void> _loadFromBackend() async {
    isLoading.value = true;
    try {
      final fetched = await _quizApi.fetchQuestions(shuffle: true);
      if (fetched.isEmpty) {
        SnackbarHelper.warning('Quiz', 'No questions returned from server.');
        return;
      }
      questions.assignAll(fetched);
      _recomputeMaxScores();
      _loadSelectionForCurrent();
    } catch (e) {
      SnackbarHelper.error('Quiz', 'Failed to load questions: $e');
    } finally {
      isLoading.value = false;
    }
  }

// optional: if you want server-side scoring
  Future<void> finishOnServer() async {
    final res = await _quizApi.submitScore(questions);
    result.value = QuizResult(
      percentByCat: Map<String, double>.from((res['percentByCat'] as Map)
              .map((k, v) => MapEntry(k, (v as num).toDouble())))
          .map((k, v) => MapEntry(QuizCategory.values.byName(k), v)),
      topSorted: (res['topSorted'] as List)
          .map((e) => MapEntry(QuizCategory.values.byName(e[0] as String),
              (e[1] as num).toDouble()))
          .toList(),
      totalAnswered: (res['totalAnswered'] as num).toInt(),
      totalQuestions: (res['totalQuestions'] as num).toInt(),
    );
    isFinished.value = true;
  }

  // ── Actions ─────────────────────────────────────────────────────────────
  void selectOption(int index) {
    selectedOption.value = index;
  }

  void nextQuestion() {
    final idx = currentIndex.value;
    if (idx < 0 || idx >= questions.length) return;

    if (selectedOption.value < 0) {
      SnackbarHelper.warning('Choose an option', 'Please select one answer.');
      return;
    }

    // Commit selection
    final q = questions[idx];
    q.answerIndex = selectedOption.value;

    // Update category score (ordinal weight)
    _score[q.category] = (_score[q.category] ?? 0) + q.weight;

    // Next or finish
    if (idx < questions.length - 1) {
      currentIndex.value = idx + 1;
      _loadSelectionForCurrent();
    } else {
      _finalizeResults();
    }
  }

  void previousQuestion() {
    if (currentIndex.value == 0) return;
    // rollback score for current answered (if any)
    final cur = questions[currentIndex.value];
    if (cur.isAnswered) {
      _score[cur.category] = max(0, (_score[cur.category] ?? 0) - cur.weight);
    }
    currentIndex.value -= 1;
    _loadSelectionForCurrent();
  }

  void jumpTo(int index) {
    if (index < 0 || index >= questions.length) return;
    currentIndex.value = index;
    _loadSelectionForCurrent();
  }

  void resetQuiz() {
    for (final q in questions) {
      q.answerIndex = null;
    }
    selectedOption.value = -1;
    currentIndex.value = 0;
    isFinished.value = false;
    result.value = null;
    _score.updateAll((_, __) => 0);
    SnackbarHelper.info('Reset', 'Quiz cleared. Ready to start again.');
  }

  // ── Results & Recommendations ───────────────────────────────────────────
  void _finalizeResults() {
    final totals = <QuizCategory, double>{};
    final entries = <MapEntry<QuizCategory, double>>[];

    int answered = questions.where((q) => q.isAnswered).length;

    for (final c in QuizCategory.values) {
      final sc = _score[c]!.toDouble();
      final maxSc = max(1, _maxScore[c]!); // avoid div by 0
      final pct = (sc / maxSc) * 100.0;
      totals[c] = pct;
      entries.add(MapEntry(c, pct));
    }

    entries.sort((a, b) => b.value.compareTo(a.value));

    result.value = QuizResult(
      percentByCat: totals,
      topSorted: entries,
      totalAnswered: answered,
      totalQuestions: questions.length,
    );
    isFinished.value = true;
  }

  /// Human-friendly roles for a category (use in results UI).
  List<String> recommendedRoles(QuizCategory c) {
    switch (c) {
      case QuizCategory.software:
        return ['Flutter Developer', 'Frontend Engineer', 'Full-Stack Dev'];
      case QuizCategory.data:
        return ['Data Analyst', 'BI Analyst', 'Junior Data Scientist'];
      case QuizCategory.design:
        return ['UI Designer', 'UX Researcher', 'Product Designer (Junior)'];
      case QuizCategory.marketing:
        return ['Digital Marketer', 'SEO Specialist', 'Content Strategist'];
      case QuizCategory.product:
        return ['Product Manager (Assoc.)', 'Business Analyst', 'Growth PM'];
      case QuizCategory.operations:
        return ['Operations Analyst', 'Project Coordinator', 'HR Assistant'];
    }
  }

  /// Target skills to develop (nice for next steps UI).
  List<String> suggestedSkills(QuizCategory c) {
    switch (c) {
      case QuizCategory.software:
        return ['Dart/Flutter', 'Git', 'REST APIs', 'SQL'];
      case QuizCategory.data:
        return ['Excel', 'SQL', 'Python (Pandas)', 'Data Viz'];
      case QuizCategory.design:
        return ['Figma', 'Wireframing', 'Usability testing', 'Design Systems'];
      case QuizCategory.marketing:
        return ['SEO/SEM', 'Analytics', 'Copywriting', 'Social Ads'];
      case QuizCategory.product:
        return [
          'Roadmapping',
          'User Research',
          'Prioritization',
          'A/B Testing'
        ];
      case QuizCategory.operations:
        return ['Process design', 'Documentation', 'Coordination', 'Reporting'];
    }
  }

  // ── Internals ───────────────────────────────────────────────────────────
  void _loadSelectionForCurrent() {
    final q = questions[currentIndex.value];
    selectedOption.value = q.answerIndex ?? -1;
  }

  void _recomputeMaxScores() {
    // max for a category = sum of each question’s maxWeight in that category
    _maxScore.updateAll((_, __) => 0);
    for (final q in questions) {
      _maxScore[q.category] = (_maxScore[q.category] ?? 0) + q.maxWeight;
    }
  }

  // void _seedQuestions() {
  //   // Likert scale text we’ll reuse (ordinal 0..3)
  //   const likert = ['Not at all', 'A little', 'Somewhat', 'A lot'];

  //   final list = <QuizQuestion>[
  //     // ── Software (4)
  //     QuizQuestion(
  //       id: 'swe_1',
  //       category: QuizCategory.software,
  //       question: 'How much do you enjoy building apps or websites?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'swe_2',
  //       category: QuizCategory.software,
  //       question: 'How comfortable are you with debugging and problem-solving?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'swe_3',
  //       category: QuizCategory.software,
  //       question:
  //           'How excited are you to learn a framework like Flutter or React?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'swe_4',
  //       category: QuizCategory.software,
  //       question: 'How interested are you in writing clean, testable code?',
  //       options: likert,
  //     ),

  //     // ── Data (3)
  //     QuizQuestion(
  //       id: 'data_1',
  //       category: QuizCategory.data,
  //       question:
  //           'How much do you enjoy working with numbers and spreadsheets?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'data_2',
  //       category: QuizCategory.data,
  //       question: 'How interested are you in SQL or data visualization tools?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'data_3',
  //       category: QuizCategory.data,
  //       question:
  //           'How comfortable are you finding patterns and insights in data?',
  //       options: likert,
  //     ),

  //     // ── Design (3)
  //     QuizQuestion(
  //       id: 'ux_1',
  //       category: QuizCategory.design,
  //       question:
  //           'How much do you enjoy crafting clean, user-friendly interfaces?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'ux_2',
  //       category: QuizCategory.design,
  //       question: 'How comfortable are you with tools like Figma?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'ux_3',
  //       category: QuizCategory.design,
  //       question:
  //           'How interested are you in user research and usability testing?',
  //       options: likert,
  //     ),

  //     // ── Marketing (3)
  //     QuizQuestion(
  //       id: 'mkt_1',
  //       category: QuizCategory.marketing,
  //       question: 'How much do you enjoy writing or content creation?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'mkt_2',
  //       category: QuizCategory.marketing,
  //       question: 'How interested are you in SEO/SEM and growth tactics?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'mkt_3',
  //       category: QuizCategory.marketing,
  //       question: 'How comfortable are you analyzing campaign performance?',
  //       options: likert,
  //     ),

  //     // ── Product (3)
  //     QuizQuestion(
  //       id: 'prd_1',
  //       category: QuizCategory.product,
  //       question: 'How much do you enjoy defining features and priorities?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'prd_2',
  //       category: QuizCategory.product,
  //       question:
  //           'How comfortable are you coordinating with cross-functional teams?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'prd_3',
  //       category: QuizCategory.product,
  //       question: 'How interested are you in user needs and product metrics?',
  //       options: likert,
  //     ),

  //     // ── Operations (3)
  //     QuizQuestion(
  //       id: 'ops_1',
  //       category: QuizCategory.operations,
  //       question: 'How much do you enjoy organizing processes and workflows?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'ops_2',
  //       category: QuizCategory.operations,
  //       question:
  //           'How comfortable are you with documentation and coordination?',
  //       options: likert,
  //     ),
  //     QuizQuestion(
  //       id: 'ops_3',
  //       category: QuizCategory.operations,
  //       question:
  //           'How interested are you in planning, scheduling, and tracking work?',
  //       options: likert,
  //     ),
  //   ];

  //   // small randomization for freshness
  //   list.shuffle(Random());
  //   questions.assignAll(list);
  // }
}
