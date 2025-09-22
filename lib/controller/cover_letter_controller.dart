import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/api_config.dart';
import '../helper_functions/snackbar_helper.dart';
import '../helper_functions/data/cover_letter_api.dart';
import 'notification_controller.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Enums / Models
/// ─────────────────────────────────────────────────────────────────────────

enum LetterTone { professional, enthusiastic, friendly, confident, concise }

enum LetterLength { short, medium, long }

enum LetterLanguage { english, france, germany }

String toneLabel(LetterTone t) {
  switch (t) {
    case LetterTone.professional:
      return 'Professional';
    case LetterTone.enthusiastic:
      return 'Enthusiastic';
    case LetterTone.friendly:
      return 'Friendly';
    case LetterTone.confident:
      return 'Confident';
    case LetterTone.concise:
      return 'Concise';
  }
}

String lengthLabel(LetterLength l) {
  switch (l) {
    case LetterLength.short:
      return 'Short';
    case LetterLength.medium:
      return 'Medium';
    case LetterLength.long:
      return 'Long';
  }
}

String languageLabel(LetterLanguage l) {
  switch (l) {
    case LetterLanguage.english:
      return 'English';
    case LetterLanguage.france:
      return 'France';
    case LetterLanguage.germany:
      return 'Germany';
  }
}

/// A generated/saved cover letter snapshot
class CoverLetterDoc {
  final String id; // timestamp-based
  final String title; // e.g., "Frontend @ Google"
  final String body;
  final DateTime createdAt;
  final String company;
  final String role;
  final Map<String, dynamic> config; // tone/length/lang etc

  CoverLetterDoc({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.company,
    required this.role,
    required this.config,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'company': company,
        'role': role,
        'config': config,
      };

  static CoverLetterDoc fromJson(Map<String, dynamic> j) => CoverLetterDoc(
        id: j['id'],
        title: j['title'],
        body: j['body'],
        createdAt: DateTime.parse(j['createdAt']),
        company: j['company'],
        role: j['role'],
        config: Map<String, dynamic>.from(j['config'] ?? {}),
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class CoverLetterController extends GetxController {
  static const _boxKeyDraft = 'cover_letter::draft';
  static const _boxKeyHistory = 'cover_letter::history';

  final _clApi = CoverLetterApi(ApiClient());
  final lastPdfUrl = RxnString();

  final _box = GetStorage();

  // Inputs
  final applicantName = ''.obs;
  final applicantEmail = ''.obs;
  final applicantPhone = ''.obs;
  final applicantLocation = ''.obs; // City, Country (optional)
  final todayDate = ''.obs; // Optional custom date string
  final hiringManager = ''.obs; // Optional; "Hiring Manager" if empty

  final jobTitle = ''.obs;
  final companyName = ''.obs;
  final skillsCSV = ''.obs; // comma separated
  final experienceSummary = ''.obs; // free text
  final achievements = <String>[].obs; // bullet points
  final jobDescriptionSnippet = ''.obs; // optional paste from JD

  // Config
  final selectedTone = LetterTone.professional.obs;
  final selectedLength = LetterLength.medium.obs;
  final selectedLanguage = LetterLanguage.english.obs;
  final selectedTemplateIndex = 0.obs; // 0..2

  // Output
  final generatedLetter = ''.obs;
  final isGenerating = false.obs;

  // History
  final history = <CoverLetterDoc>[].obs;

  // Derived
  int get wordCount => _wordCount(generatedLetter.value);
  int get charCount => generatedLetter.value.length;

  // Init
  @override
  void onInit() {
    super.onInit();
    _restoreDraft();
    _loadHistory();
  }

  // ── Actions

  void setApplicant({
    String? name,
    String? email,
    String? phone,
    String? location,
  }) {
    if (name != null) applicantName.value = name;
    if (email != null) applicantEmail.value = email;
    if (phone != null) applicantPhone.value = phone;
    if (location != null) applicantLocation.value = location;
    _saveDraft();
  }

  void setJob({
    String? title,
    String? company,
    String? skillsCsv,
    String? experience,
    String? jdSnippet,
  }) {
    if (title != null) jobTitle.value = title;
    if (company != null) companyName.value = company;
    if (skillsCsv != null) skillsCSV.value = skillsCsv;
    if (experience != null) experienceSummary.value = experience;
    if (jdSnippet != null) jobDescriptionSnippet.value = jdSnippet;
    _saveDraft();
  }

  void setMeta({
    String? manager,
    String? date,
  }) {
    if (manager != null) hiringManager.value = manager;
    if (date != null) todayDate.value = date;
    _saveDraft();
  }

  void addAchievement(String line) {
    final clean = line.trim();
    if (clean.isEmpty) return;
    achievements.add(clean);
    _saveDraft();
  }

  void removeAchievementAt(int index) {
    if (index < 0 || index >= achievements.length) return;
    achievements.removeAt(index);
    _saveDraft();
  }

  void setTone(LetterTone t) {
    selectedTone.value = t;
    _saveDraft();
  }

  void setLength(LetterLength l) {
    selectedLength.value = l;
    _saveDraft();
  }

  void setLanguage(LetterLanguage l) {
    selectedLanguage.value = l;
    _saveDraft();
  }

  void setTemplateIndex(int i) {
    if (i < 0 || i > 2) return;
    selectedTemplateIndex.value = i;
    _saveDraft();
  }

  /// Validate inputs before generating
  bool validate() {
    if (jobTitle.value.trim().isEmpty ||
        companyName.value.trim().isEmpty ||
        skillsCSV.value.trim().isEmpty ||
        experienceSummary.value.trim().isEmpty) {
      SnackbarHelper.warning(
        'Missing fields',
        'Please add job title, company, skills and experience summary.',
      );
      return false;
    }
    // Optional: encourage applicant name but don't block
    if (applicantName.value.trim().isEmpty) {
      SnackbarHelper.info('Tip', 'Add your name for a more polished letter.');
    }
    return true;
  }

  /// Generate letter (sync, template-based). Replace with AI later if needed.
  Future<void> generate() async {
    if (!validate()) return;

    isGenerating.value = true;
    try {
      final req = CoverLetterGenRequest(
        applicantName: applicantName.value,
        applicantEmail: applicantEmail.value,
        applicantPhone: applicantPhone.value,
        applicantLocation: applicantLocation.value,
        todayDate: todayDate.value,
        hiringManager: hiringManager.value,
        jobTitle: jobTitle.value,
        companyName: companyName.value,
        skillsCSV: skillsCSV.value,
        experienceSummary: experienceSummary.value,
        achievements: achievements.toList(),
        jobDescriptionSnippet: jobDescriptionSnippet.value,
        tone: toneLabel(selectedTone.value)
            .toLowerCase(), // map to backend strings
        length: lengthLabel(selectedLength.value).toLowerCase(),
        language: languageLabel(selectedLanguage.value).toLowerCase(),
        templateIndex: selectedTemplateIndex.value,
      );

      final res = await _clApi.generate(req);
      generatedLetter.value = res.body;
      lastPdfUrl.value = res.pdfUrl;

      // save to history
      final id = res.id;
      final doc = CoverLetterDoc(
        id: id,
        title: res.title,
        body: res.body,
        createdAt: DateTime.parse(res.createdAt),
        company: res.company,
        role: res.role,
        config: {
          'tone': toneLabel(selectedTone.value),
          'length': lengthLabel(selectedLength.value),
          'language': languageLabel(selectedLanguage.value),
          'template': selectedTemplateIndex.value,
          'pdfUrl': res.pdfUrl,
        },
      );
      history.insert(0, doc);
      _persistHistory();

      // 🔔 Notification on success
      Get.find<NotificationController>().pushSystem(
        'Cover letter generated',
        'Your cover letter for ${res.role} at ${res.company} is ready.',
        deepLink: (res.pdfUrl.isNotEmpty) ? res.pdfUrl : '/cover-letter',
        meta: {
          'docId': id,
          'title': res.title,
          'role': res.role,
          'company': res.company,
          'pdfUrl': res.pdfUrl,
        },
      );

      SnackbarHelper.success('Generated', 'Your cover letter is ready.');
      _saveDraft();
    } catch (e) {
      SnackbarHelper.error('Failed', 'Could not generate the letter.');
    } finally {
      isGenerating.value = false;
    }
  }

  /// Save current output to history
  void saveToHistory() {
    if (generatedLetter.value.trim().isEmpty) {
      SnackbarHelper.info('Nothing to save', 'Generate a letter first.');
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final title = '${jobTitle.value} @ ${companyName.value}';
    final doc = CoverLetterDoc(
      id: id,
      title: title,
      body: generatedLetter.value,
      createdAt: DateTime.now(),
      company: companyName.value,
      role: jobTitle.value,
      config: {
        'tone': toneLabel(selectedTone.value),
        'length': lengthLabel(selectedLength.value),
        'language': languageLabel(selectedLanguage.value),
        'template': selectedTemplateIndex.value,
      },
    );
    history.insert(0, doc);
    _persistHistory();
    SnackbarHelper.success('Saved', 'Added to your letters.');
  }

  void deleteFromHistory(String id) {
    history.removeWhere((d) => d.id == id);
    _persistHistory();
    SnackbarHelper.info('Deleted', 'Removed from your letters.');
  }

  /// Copy current letter to clipboard
  Future<void> copyToClipboard() async {
    if (generatedLetter.value.trim().isEmpty) {
      SnackbarHelper.info('Nothing to copy', 'Generate a letter first.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: generatedLetter.value));
    SnackbarHelper.success('Copied', 'Letter copied to clipboard.');
  }

  /// Export to PDF (placeholder as requested)
  Future<void> openPdfInBrowser() async {
    final path = lastPdfUrl.value ?? '';
    if (path.isEmpty) {
      SnackbarHelper.info('No PDF', 'Generate the letter first.');
      return;
    }

    try {
      // If backend returned an absolute URL, use it directly
      Uri url;
      if (path.startsWith('http://') || path.startsWith('https://')) {
        url = Uri.parse(path);
      } else {
        // Build
        final base = ApiConfig.baseUrl;
        final baseUri = Uri.parse(base);
        final origin = Uri.parse('${baseUri.scheme}://${baseUri.authority}');
        url = origin.resolve(path);
      }
      bool launched = false;

      // Try opening in external app/browser
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      launched = ok;
      if (!ok) {
        // Fallback to in-app web view
        final okInApp = await launchUrl(url, mode: LaunchMode.inAppWebView);
        if (!okInApp) {
          SnackbarHelper.error('Open failed', 'Could not launch the PDF URL.');
        }
      }

      if (launched) {
        Get.find<NotificationController>().pushSystem(
          'Opened PDF',
          'Cover letter PDF opened successfully.',
          deepLink: url.toString(),
          meta: {'pdfUrl': url.toString()},
          markRead: true,
        );
      } else {
        Get.find<NotificationController>().pushSystem(
          'PDF open failed',
          'Could not launch the cover letter PDF.',
          meta: {'pdfUrl': path},
        );
      }
    } catch (e) {
      SnackbarHelper.error('Open failed', 'Could not launch the PDF URL.');
    }
  }

  /// Clear everything
  void resetAll() {
    applicantName.value = '';
    applicantEmail.value = '';
    applicantPhone.value = '';
    applicantLocation.value = '';
    todayDate.value = '';
    hiringManager.value = '';

    jobTitle.value = '';
    companyName.value = '';
    skillsCSV.value = '';
    experienceSummary.value = '';
    jobDescriptionSnippet.value = '';
    achievements.clear();

    selectedTone.value = LetterTone.professional;
    selectedLength.value = LetterLength.medium;
    selectedLanguage.value = LetterLanguage.english;
    selectedTemplateIndex.value = 0;

    generatedLetter.value = '';
  }

  // ───────────────────────────────────────────────────────────────────────
  // Internal: Draft persistence & History
  // ───────────────────────────────────────────────────────────────────────

  void _saveDraft() {
    final draft = {
      'applicantName': applicantName.value,
      'applicantEmail': applicantEmail.value,
      'applicantPhone': applicantPhone.value,
      'applicantLocation': applicantLocation.value,
      'todayDate': todayDate.value,
      'hiringManager': hiringManager.value,
      'jobTitle': jobTitle.value,
      'companyName': companyName.value,
      'skillsCSV': skillsCSV.value,
      'experienceSummary': experienceSummary.value,
      'jobDescriptionSnippet': jobDescriptionSnippet.value,
      'achievements': achievements.toList(),
      'tone': selectedTone.value.index,
      'length': selectedLength.value.index,
      'language': selectedLanguage.value.index,
      'template': selectedTemplateIndex.value,
      'generatedLetter': generatedLetter.value,
    };
    _box.write(_boxKeyDraft, jsonEncode(draft));
  }

  void _restoreDraft() {
    final raw = _box.read(_boxKeyDraft);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw);
      applicantName.value = j['applicantName'] ?? '';
      applicantEmail.value = j['applicantEmail'] ?? '';
      applicantPhone.value = j['applicantPhone'] ?? '';
      applicantLocation.value = j['applicantLocation'] ?? '';
      todayDate.value = j['todayDate'] ?? '';
      hiringManager.value = j['hiringManager'] ?? '';
      jobTitle.value = j['jobTitle'] ?? '';
      companyName.value = j['companyName'] ?? '';
      skillsCSV.value = j['skillsCSV'] ?? '';
      experienceSummary.value = j['experienceSummary'] ?? '';
      jobDescriptionSnippet.value = j['jobDescriptionSnippet'] ?? '';
      achievements.assignAll(List<String>.from(j['achievements'] ?? []));
      selectedTone.value = LetterTone
          .values[(j['tone'] ?? 0).clamp(0, LetterTone.values.length - 1)];
      selectedLength.value = LetterLength
          .values[(j['length'] ?? 1).clamp(0, LetterLength.values.length - 1)];
      selectedLanguage.value = LetterLanguage.values[
          (j['language'] ?? 0).clamp(0, LetterLanguage.values.length - 1)];
      selectedTemplateIndex.value = (j['template'] ?? 0).clamp(0, 2);
      generatedLetter.value = j['generatedLetter'] ?? '';
    } catch (_) {
      // ignore malformed draft
    }
  }

  void _persistHistory() {
    final arr = history.map((d) => d.toJson()).toList();
    _box.write(_boxKeyHistory, jsonEncode(arr));
  }

  void _loadHistory() {
    final raw = _box.read(_boxKeyHistory);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => CoverLetterDoc.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      history
          .assignAll(list..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    } catch (_) {
      // ignore malformed
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // Letter builder (3 templates × tones × lengths × language)
  // ───────────────────────────────────────────────────────────────────────

  int _wordCount(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return words.length;
  }
}
