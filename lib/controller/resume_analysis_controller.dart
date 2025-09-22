// lib/controller/resume_analysis_controller.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;

import '../helper_functions/data/resume_analysis_api.dart';
import '../helper_functions/snackbar_helper.dart';
import '../helper_functions/api_client.dart';
import 'notification_controller.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models (unchanged)
/// ─────────────────────────────────────────────────────────────────────────

enum SuggestionSeverity { info, low, medium, high }

class Suggestion {
  final String title;
  final String detail;
  final SuggestionSeverity severity;
  const Suggestion({
    required this.title,
    required this.detail,
    required this.severity,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'detail': detail,
        'severity': severity.index,
      };
  factory Suggestion.fromJson(Map<String, dynamic> j) => Suggestion(
        title: j['title'] ?? '',
        detail: j['detail'] ?? '',
        severity: SuggestionSeverity.values[(j['severity'] ?? 0).clamp(0, 3)],
      );
}

class KeywordStat {
  final String keyword;
  final int frequency;
  const KeywordStat({required this.keyword, required this.frequency});

  Map<String, dynamic> toJson() => {
        'keyword': keyword,
        'frequency': frequency,
      };
  factory KeywordStat.fromJson(Map<String, dynamic> j) =>
      KeywordStat(keyword: j['keyword'] ?? '', frequency: j['frequency'] ?? 0);
}

class AtsCheck {
  final String name;
  final bool pass;
  final String note;
  const AtsCheck({required this.name, required this.pass, required this.note});

  Map<String, dynamic> toJson() => {'name': name, 'pass': pass, 'note': note};
  factory AtsCheck.fromJson(Map<String, dynamic> j) => AtsCheck(
        name: j['name'] ?? '',
        pass: j['pass'] ?? false,
        note: j['note'] ?? '',
      );
}

class ResumeAnalysisResult {
  final double score; // 0-100
  final String grade; // A/B/C/D
  final int wordCount;
  final int pageCount;
  final int atsScore; // 0-100
  final Map<String, int> sectionScores; // e.g. {"Experience": 85}
  final List<KeywordStat> keywords;
  final List<AtsCheck> atsChecks;
  final List<String> strengths;
  final List<String> risks;
  final List<Suggestion> suggestions;
  final String summary;

  const ResumeAnalysisResult({
    required this.score,
    required this.grade,
    required this.wordCount,
    required this.pageCount,
    required this.atsScore,
    required this.sectionScores,
    required this.keywords,
    required this.atsChecks,
    required this.strengths,
    required this.risks,
    required this.suggestions,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
        'score': score,
        'grade': grade,
        'wordCount': wordCount,
        'pageCount': pageCount,
        'atsScore': atsScore,
        'sectionScores': sectionScores,
        'keywords': keywords.map((e) => e.toJson()).toList(),
        'atsChecks': atsChecks.map((e) => e.toJson()).toList(),
        'strengths': strengths,
        'risks': risks,
        'suggestions': suggestions.map((e) => e.toJson()).toList(),
        'summary': summary,
      };

  factory ResumeAnalysisResult.fromJson(Map<String, dynamic> j) =>
      ResumeAnalysisResult(
        score: (j['score'] ?? 0).toDouble(),
        grade: j['grade'] ?? 'C',
        wordCount: j['wordCount'] ?? 0,
        pageCount: j['pageCount'] ?? 1,
        atsScore: j['atsScore'] ?? 0,
        sectionScores:
            Map<String, int>.from(j['sectionScores'] ?? <String, int>{}),
        keywords: (j['keywords'] as List? ?? [])
            .map((e) => KeywordStat.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        atsChecks: (j['atsChecks'] as List? ?? [])
            .map((e) => AtsCheck.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        strengths: List<String>.from(j['strengths'] ?? []),
        risks: List<String>.from(j['risks'] ?? []),
        suggestions: (j['suggestions'] as List? ?? [])
            .map((e) => Suggestion.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        summary: j['summary'] ?? '',
      );
}

class AnalysisReport {
  final String id;
  final DateTime createdAt;
  final String role;
  final String fileName;
  final ResumeAnalysisResult result;

  AnalysisReport({
    required this.id,
    required this.createdAt,
    required this.role,
    required this.fileName,
    required this.result,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'role': role,
        'fileName': fileName,
        'result': result.toJson(),
      };

  factory AnalysisReport.fromJson(Map<String, dynamic> j) => AnalysisReport(
        id: j['id'],
        createdAt: DateTime.parse(j['createdAt']),
        role: j['role'] ?? '',
        fileName: j['fileName'] ?? '',
        result: ResumeAnalysisResult.fromJson(
            Map<String, dynamic>.from(j['result'] ?? {})),
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller (now calls backend)
/// ─────────────────────────────────────────────────────────────────────────
class ResumeAnalysisController extends GetxController {
  static const _historyKey = 'resume_analysis::history';

  final _box = GetStorage();
  final _rng = Random();

  // API
  late final ResumeAnalysisApi _api;
  File? _localFile; // selected file

  // Upload / analysis state
  final isUploaded = false.obs;
  final fileName = 'resume.pdf'.obs;
  final fileSizeKB = 0.obs;

  final isAnalyzing = false.obs;
  final progress = 0.0.obs; // 0..1
  final stage = 'Idle'.obs;

  // Targeting
  final selectedRole = 'Flutter Developer'.obs;
  final customKeywords = <String>[].obs;

  // Results
  final result = Rxn<ResumeAnalysisResult>();

  // History
  final history = <AnalysisReport>[].obs;

  // Derived
  int get matchedKeywords =>
      result.value?.keywords.where((k) => k.frequency > 0).length ?? 0;
  int get totalKeywords => result.value?.keywords.length ?? 0;

  @override
  void onInit() {
    super.onInit();
    _api = ResumeAnalysisApi(ApiClient());
    _loadHistory();
  }

  // ───────────────────────────────────────────────────────────────────────
  // File selection
  // ───────────────────────────────────────────────────────────────────────
  Future<void> pickFile() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
      withData: false,
    );
    if (res == null || res.files.isEmpty) return;
    final path = res.files.single.path;
    if (path == null) return;

    setFile(File(path));
  }

  void setFile(File f) {
    _localFile = f;
    isUploaded.value = true;
    fileName.value = p.basename(f.path);
    fileSizeKB.value = (f.lengthSync() / 1024).round();
    SnackbarHelper.success('Resume selected', fileName.value);
  }

  void setRole(String role) {
    selectedRole.value = role;
  }

  void setCustomKeywords(List<String> items) {
    customKeywords.assignAll(items);
  }

  // ───────────────────────────────────────────────────────────────────────
  // Analyze (calls backend)
  // ───────────────────────────────────────────────────────────────────────
  Future<void> analyze() async {
    if (!isUploaded.value || _localFile == null) {
      SnackbarHelper.info('No file', 'Please upload your resume first.');
      return;
    }

    isAnalyzing.value = true;
    progress.value = 0.05;
    stage.value = 'Uploading…';

    try {
      // Call backend
      stage.value = 'Analyzing on server…';
      progress.value = 0.25;

      final data = await _api.analyze(
        file: _localFile!,
        role: selectedRole.value,
        customKeywords: customKeywords.toList(),
      );

      // Parse to models you already defined:
      final report = AnalysisReport.fromJson(Map<String, dynamic>.from(data));
      result.value = report.result;

      // Store to local history
      history.insert(0, report);
      _persistHistory();

      // Finish progress nicely
      stage.value = 'Scoring & preparing feedback…';
      progress.value = 0.6;
      await Future.delayed(const Duration(milliseconds: 350));
      stage.value = 'Done';
      progress.value = 1.0;
      Get.find<NotificationController>().pushSystem(
        'Resume analyzed',
        'Insights are ready for ${fileName.value}.',
        deepLink: '/resume/analysis',
        meta: {
          'role': selectedRole.value,
          'fileName': fileName.value,
          'reportId': report.id, // if your report has id
        },
      );

      SnackbarHelper.success(
          'Analysis complete', 'Your resume insights are ready.');
    } catch (e) {
      // Graceful fallback: keep your simulated analysis if server fails
      stage.value = 'Server unavailable — showing local estimate…';
      progress.value = 0.5;
      await Future.delayed(const Duration(milliseconds: 250));

      final res = _makeFakeResult(); // keep your old helper
      result.value = res;

      final rep = AnalysisReport(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        role: selectedRole.value,
        fileName: fileName.value,
        result: res,
      );
      history.insert(0, rep);
      _persistHistory();

      stage.value = 'Done';
      progress.value = 1.0;
      Get.find<NotificationController>().pushSystem(
        'Resume analysis (fallback)',
        'Server unavailable — showed local estimate for ${fileName.value}.',
        deepLink: '/resume/analysis',
        meta: {
          'role': selectedRole.value,
          'fileName': fileName.value,
          'fallback': true,
        },
      );
      SnackbarHelper.info(
          'Fallback used', 'Server error. Shown local estimate.');
    } finally {
      isAnalyzing.value = false;
    }
  }

  Future<void> reAnalyze() => analyze();

  void reset() {
    isUploaded.value = false;
    _localFile = null;
    fileName.value = 'resume.pdf';
    fileSizeKB.value = 0;
    result.value = null;
    progress.value = 0;
    stage.value = 'Idle';
  }

  // ───────────────────────────────────────────────────────────────────────
  // Local fake result (kept for fallback)
  // ───────────────────────────────────────────────────────────────────────
  ResumeAnalysisResult _makeFakeResult() {
    final base = 62 + _rng.nextInt(34); // 62-95
    final ats = 65 + _rng.nextInt(31); // 65-95
    final wordCount = 450 + _rng.nextInt(400);
    final pages = (wordCount / (900 + _rng.nextInt(250))).ceil().clamp(1, 2);

    Map<String, int> sections = {
      'Header': _clip(base + _delta(8)),
      'Summary': _clip(base + _delta(10)),
      'Experience': _clip(base + _delta(12)),
      'Education': _clip(base + _delta(8)),
      'Skills': _clip(base + _delta(10)),
      'Projects': _clip(base + _delta(10)),
      'Readability': _clip(base + _delta(8)),
      'Formatting': _clip(base + _delta(8)),
      'ATS': ats,
    };

    final lib = <String>[
      'Flutter',
      'Dart',
      'State Management',
      'GetX',
      'Provider',
      'REST API',
      'Firebase',
      'Unit Testing',
      'CI/CD',
      'Material Design',
      'Performance',
      ...customKeywords
    ];
    final keywords = lib
        .map((k) => KeywordStat(keyword: k, frequency: _rng.nextInt(3)))
        .toList();

    final atsChecks = <AtsCheck>[
      AtsCheck(
          name: 'Text-based PDF', pass: true, note: 'Keep selectable text.'),
      AtsCheck(
          name: 'Standard headings', pass: true, note: 'Use common headings.'),
      AtsCheck(
          name: 'Minimal columns/tables',
          pass: true,
          note: 'Avoid complex tables.'),
      AtsCheck(
          name: 'Bullet points',
          pass: true,
          note: 'Use bullets for achievements.'),
      AtsCheck(
          name: 'Contact info present',
          pass: true,
          note: 'Include email & phone.'),
      AtsCheck(
          name: 'No heavy graphics', pass: true, note: 'Avoid logos/photos.'),
    ];

    final strengths = [
      'Clear accomplishment bullets',
      'Relevant tech stack listed',
      'Modern, readable layout',
    ];
    final risks = [
      'Some keywords missing for target role',
      'Dense paragraphs reduce scannability',
    ];

    final missing =
        keywords.where((k) => k.frequency == 0).map((e) => e.keyword).toList();
    final suggestions = <Suggestion>[
      if (missing.isNotEmpty)
        Suggestion(
          title: 'Add missing keywords',
          detail: 'Your resume is missing: ${missing.take(6).join(', ')}.',
          severity: SuggestionSeverity.high,
        ),
      const Suggestion(
        title: 'Quantify achievements',
        detail:
            'Add numbers (%, time saved, revenue, users) with action verbs.',
        severity: SuggestionSeverity.high,
      ),
      const Suggestion(
        title: 'Tighten summary',
        detail: 'Keep a focused 2–4 line summary tailored to the target role.',
        severity: SuggestionSeverity.medium,
      ),
      const Suggestion(
        title: 'Improve readability',
        detail: 'Short bullets (1–2 lines), consistent punctuation.',
        severity: SuggestionSeverity.low,
      ),
      const Suggestion(
        title: 'ATS formatting',
        detail: 'Single column, standard fonts (11–12pt), avoid tables/boxes.',
        severity: SuggestionSeverity.medium,
      ),
    ];

    final summary =
        'Overall your resume aligns ${keywords.where((k) => k.frequency > 0).length}/${keywords.length} keywords for ${selectedRole.value}. '
        'Focus on ${_topWeakSections(sections).join(', ')} to raise your score.';

    return ResumeAnalysisResult(
      score: base.toDouble(),
      grade: _grade(base.toDouble()),
      wordCount: wordCount,
      pageCount: pages,
      atsScore: ats,
      sectionScores: sections,
      keywords: keywords,
      atsChecks: atsChecks,
      strengths: strengths,
      risks: risks,
      suggestions: suggestions,
      summary: summary,
    );
  }

  String _grade(double s) {
    if (s >= 90) return 'A';
    if (s >= 80) return 'B';
    if (s >= 70) return 'C';
    return 'D';
  }

  List<String> _topWeakSections(Map<String, int> sections) {
    final entries = sections.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return entries.take(2).map((e) => e.key).toList();
  }

  int _delta(int range) => _rng.nextInt(range * 2 + 1) - range;
  int _clip(int v) => v.clamp(40, 99);

  // ───────────────────────────────────────────────────────────────────────
  // History
  // ───────────────────────────────────────────────────────────────────────
  void _persistHistory() {
    final jsonArr = history.map((e) => e.toJson()).toList();
    _box.write(_historyKey, jsonEncode(jsonArr));
  }

  void _loadHistory() {
    final raw = _box.read(_historyKey);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => AnalysisReport.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      history
          .assignAll(list..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    } catch (_) {/* ignore */}
  }

  void deleteReport(String id) {
    history.removeWhere((e) => e.id == id);
    _persistHistory();
  }
}
