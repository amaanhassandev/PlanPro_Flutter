import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../firebase_repo/auth_repo.dart';
import '../firebase_repo/careerprofile_repo.dart';
import '../helper_functions/api_client.dart';
import '../helper_functions/api_config.dart';
import '../helper_functions/data/resume_api.dart';
import '../helper_functions/snackbar_helper.dart';
import 'notification_controller.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models
/// ─────────────────────────────────────────────────────────────────────────

class EducationItem {
  String school;
  String degree; // e.g., Bachelor of Science
  String field; // e.g., Computer Science
  String country;
  String city;
  String start; // YYYY-MM or year
  String end; // YYYY-MM or "Present"

  EducationItem({
    required this.school,
    required this.degree,
    required this.field,
    required this.country,
    required this.city,
    required this.start,
    required this.end,
  });

  Map<String, dynamic> toJson() => {
        'school': school,
        'degree': degree,
        'field': field,
        'country': country,
        'city': city,
        'start': start,
        'end': end,
      };

  static EducationItem fromJson(Map<String, dynamic> j) => EducationItem(
        school: j['school'] ?? '',
        degree: j['degree'] ?? '',
        field: j['field'] ?? '',
        country: j['country'] ?? '',
        city: j['city'] ?? '',
        start: j['start'] ?? '',
        end: j['end'] ?? '',
      );
}

class ExperienceItem {
  String employer;
  String title; // e.g., Software Engineer
  String city;
  String country;
  String start; // YYYY-MM or Year
  String end; // YYYY-MM or "Present"
  List<String> bullets; // achievements/responsibilities

  ExperienceItem({
    required this.employer,
    required this.title,
    required this.city,
    required this.country,
    required this.start,
    required this.end,
    List<String>? bullets,
  }) : bullets = bullets ?? [];

  Map<String, dynamic> toJson() => {
        'employer': employer,
        'title': title,
        'city': city,
        'country': country,
        'start': start,
        'end': end,
        'bullets': bullets,
      };

  static ExperienceItem fromJson(Map<String, dynamic> j) => ExperienceItem(
        employer: j['employer'] ?? '',
        title: j['title'] ?? '',
        city: j['city'] ?? '',
        country: j['country'] ?? '',
        start: j['start'] ?? '',
        end: j['end'] ?? '',
        bullets: List<String>.from(j['bullets'] ?? []),
      );
}

class ProjectItem {
  String name;
  String tech; // short tech stack
  String description;
  String? link; // optional URL
  List<String> bullets;

  ProjectItem({
    required this.name,
    required this.tech,
    required this.description,
    this.link,
    List<String>? bullets,
  }) : bullets = bullets ?? [];

  Map<String, dynamic> toJson() => {
        'name': name,
        'tech': tech,
        'description': description,
        'link': link,
        'bullets': bullets,
      };

  static ProjectItem fromJson(Map<String, dynamic> j) => ProjectItem(
        name: j['name'] ?? '',
        tech: j['tech'] ?? '',
        description: j['description'] ?? '',
        link: j['link'],
        bullets: List<String>.from(j['bullets'] ?? []),
      );
}

class CertificationItem {
  String name;
  String issuer;
  String year; // YYYY

  CertificationItem(
      {required this.name, required this.issuer, required this.year});

  Map<String, dynamic> toJson() => {
        'name': name,
        'issuer': issuer,
        'year': year,
      };

  static CertificationItem fromJson(Map<String, dynamic> j) =>
      CertificationItem(
        name: j['name'] ?? '',
        issuer: j['issuer'] ?? '',
        year: j['year'] ?? '',
      );
}

class ResumeDoc {
  final String id;
  final String title;
  final String body; // plain text preview body (for quick view)
  final DateTime createdAt;
  final Map<String, dynamic> snapshot; // full snapshot of resume state

  ResumeDoc({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.snapshot,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'snapshot': snapshot,
      };

  static ResumeDoc fromJson(Map<String, dynamic> j) => ResumeDoc(
        id: j['id'],
        title: j['title'],
        body: j['body'],
        createdAt: DateTime.parse(j['createdAt']),
        snapshot: Map<String, dynamic>.from(j['snapshot'] ?? {}),
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Config
/// ─────────────────────────────────────────────────────────────────────────
enum ResumeTemplate { classic, clean, modern }

enum ResumeDensity { compact, normal, roomy }

String resumeTemplateLabel(ResumeTemplate t) {
  switch (t) {
    case ResumeTemplate.classic:
      return 'Classic';
    case ResumeTemplate.clean:
      return 'Clean';
    case ResumeTemplate.modern:
      return 'Modern';
  }
}

String resumeDensityLabel(ResumeDensity d) {
  switch (d) {
    case ResumeDensity.compact:
      return 'Compact';
    case ResumeDensity.normal:
      return 'Normal';
    case ResumeDensity.roomy:
      return 'Roomy';
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class ResumeController extends GetxController {
  final FirebaseAuthRepository _authRepo = Get.find<FirebaseAuthRepository>();
  final CareerProfileRepository _careerRepo =
      Get.find<CareerProfileRepository>();
  final _box = GetStorage();

  // NEW: API
  final ResumeApi _api = ResumeApi(ApiClient());

  static const _boxKeyDraft = 'resume::draft';
  static const _boxKeyHistory = 'resume::history';

  // Header / Personal
  final fullName = ''.obs;
  final titleLine = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final location = ''.obs;
  final linkedin = ''.obs;
  final github = ''.obs;
  final website = ''.obs;

  // Summary
  final professionalSummary = ''.obs;

  // Lists
  final skills = <String>[].obs;
  final languages = <String>[].obs;
  final orgSkills = <String>[].obs;

  final education = <EducationItem>[].obs;
  final experience = <ExperienceItem>[].obs;
  final projects = <ProjectItem>[].obs;
  final certifications = <CertificationItem>[].obs;

  // UI Config
  final selectedTemplate = ResumeTemplate.modern.obs;
  final selectedDensity = ResumeDensity.normal.obs;
  final accentColorHex = '1F6FEB'.obs;

  // Toggles
  final showProjects = true.obs;
  final showCerts = true.obs;
  final showLanguages = true.obs;
  final showOrgSkills = true.obs;
  final showSummary = true.obs;

  // Optional ATS hints (use in UI if you want)
  final jobTitleTarget = ''.obs;
  final jobDescriptionSnippet = ''.obs;

  // Output
  final previewText = ''.obs;
  final isGenerating = false.obs;

  // Server PDF bits
  final lastPdfUrl = ''.obs; // e.g. /api/v1/resume/pdf/<id>
  final lastDocId = ''.obs;
  final history = <ResumeDoc>[].obs;

  // Derived
  int get wordCount => _wordCount(previewText.value);

  @override
  void onInit() {
    super.onInit();
    _restoreDraft();
    _loadHistory();
    _importFromCareerProfile();
  }

  // ────────────────────────────────────────────────────────────────────
  // Import from profile (same as your previous code)
  // ────────────────────────────────────────────────────────────────────
  Future<void> _importFromCareerProfile() async {
    try {
      final uid = _authRepo.currentUser?.uid;
      if (uid == null) return;
      final data = await _careerRepo.fetch(uid);
      if (data == null) return;

      final p = Map<String, dynamic>.from(data['personal'] ?? {});
      if (p.isNotEmpty) {
        if ((p['fullName'] ?? '').toString().isNotEmpty)
          fullName.value = p['fullName'].toString();
        if ((p['email'] ?? '').toString().isNotEmpty)
          email.value = p['email'].toString();
        if ((p['phone'] ?? '').toString().isNotEmpty)
          phone.value = p['phone'].toString();
        final city = (p['city'] ?? '').toString();
        final country = (p['country'] ?? '').toString();
        location.value =
            [city, country].where((s) => s.trim().isNotEmpty).join(', ');
        final li = (p['linkedin'] ?? '').toString();
        if (li.isNotEmpty) linkedin.value = li;
      }
      final skillsMap = Map<String, dynamic>.from(data['skills'] ?? {});
      final tech = List<String>.from(skillsMap['technical'] ?? const []);
      final soft = List<String>.from(skillsMap['soft'] ?? const []);
      if (tech.isNotEmpty || soft.isNotEmpty) {
        final set = <String>{...tech, ...soft};
        skills.assignAll(set.toList());
      }
      final langs = List.from(data['languages'] ?? const []);
      if (langs.isNotEmpty) {
        languages.assignAll(langs.map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          final lang = (m['language'] ?? '').toString();
          final prof = (m['proficiency'] ?? '').toString();
          return prof.isNotEmpty ? '$lang ($prof)' : lang;
        }).where((s) => s.trim().isNotEmpty));
      }
      final edus = List.from(data['education'] ?? const []);
      if (edus.isNotEmpty) {
        education.assignAll(edus.map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return EducationItem(
            school: (m['institute'] ?? '').toString(),
            degree: (m['degree'] ?? '').toString(),
            field: (m['fieldOfStudy'] ?? '').toString(),
            country: (m['country'] ?? '').toString(),
            city: (m['city'] ?? '').toString(),
            start: '',
            end: (m['graduationYear']?.toString() ?? ''),
          );
        }));
      }
      final exps = List.from(data['experience'] ?? const []);
      if (exps.isNotEmpty) {
        experience.assignAll(exps.map((x) {
          final m = Map<String, dynamic>.from(x as Map);
          final resp = (m['responsibilities'] ?? '').toString();
          final bullets = resp
              .split(RegExp(r'(\n|•|-{1,2} )'))
              .map((s) => s.replaceAll(RegExp(r'^[•\-\s]+'), '').trim())
              .where((s) => s.isNotEmpty && s.length > 1)
              .toList();
          final isCurrent = (m['isCurrent'] ?? false) == true;
          return ExperienceItem(
            employer: (m['employer'] ?? '').toString(),
            title: (m['designation'] ?? '').toString(),
            city: (m['city'] ?? '').toString(),
            country: (m['country'] ?? '').toString(),
            start: (m['fromDate'] ?? '').toString(),
            end: isCurrent ? 'Present' : (m['toDate'] ?? '').toString(),
            bullets: bullets,
          );
        }));
      }
    } catch (_) {}
  }

  // ────────────────────────────────────────────────────────────────────
  // Generate via backend (ATS polish + PDF)
  // ────────────────────────────────────────────────────────────────────
  Future<void> generatePreview() async {
    isGenerating.value = true;
    try {
      final dto = _buildRequestDto();
      final res = await _api.generate(dto);

      previewText.value = res.previewText;
      lastPdfUrl.value = res.pdfUrl;
      lastDocId.value = res.id;

      _saveDraft();

      // 🔔 Success notification
      Get.find<NotificationController>().pushSystem(
        'Resume preview updated',
        'Your resume preview is ready.',
        deepLink: ((res.pdfUrl).isNotEmpty) ? res.pdfUrl : '/resume/preview',
        meta: {
          'docId': res.id,
          'pdfUrl': res.pdfUrl,
        },
      );

      SnackbarHelper.success(
          'Preview updated', 'Your resume preview is ready.');
    } catch (e) {
      SnackbarHelper.error('Failed', 'Could not generate resume.');

      // 🔔 Failure notification
      Get.find<NotificationController>().pushSystem(
        'Resume preview failed',
        'We couldn’t generate your resume preview.',
        meta: {
          'error': e.toString(),
        },
      );
    } finally {
      isGenerating.value = false;
    }
  }

  ResumeRequestDto _buildRequestDto() {
    String tmpl(ResumeTemplate t) => switch (t) {
          ResumeTemplate.classic => 'classic',
          ResumeTemplate.clean => 'clean',
          ResumeTemplate.modern => 'modern',
        };
    String dens(ResumeDensity d) => switch (d) {
          ResumeDensity.compact => 'compact',
          ResumeDensity.normal => 'normal',
          ResumeDensity.roomy => 'roomy',
        };

    final edus = education
        .map((e) => ResumeEducationDto(
              school: e.school,
              degree: e.degree,
              field: e.field,
              country: e.country,
              city: e.city,
              start: e.start,
              end: e.end,
            ))
        .toList();

    final exps = experience
        .map((e) => ResumeExperienceDto(
              employer: e.employer,
              title: e.title,
              city: e.city,
              country: e.country,
              start: e.start,
              end: e.end,
              bullets: e.bullets,
            ))
        .toList();

    final projs = projects
        .map((p) => ResumeProjectDto(
              name: p.name,
              tech: p.tech,
              description: p.description,
              link: p.link,
              bullets: p.bullets,
            ))
        .toList();

    final certs = certifications
        .map((c) => ResumeCertificationDto(
            name: c.name, issuer: c.issuer, year: c.year))
        .toList();

    return ResumeRequestDto(
      fullName: fullName.value,
      titleLine: titleLine.value,
      email: email.value,
      phone: phone.value,
      location: location.value,
      linkedin: linkedin.value,
      github: github.value,
      website: website.value,
      professionalSummary: professionalSummary.value,
      skills: skills.toList(),
      languages: languages.toList(),
      orgSkills: orgSkills.toList(),
      education: edus,
      experience: exps,
      projects: projs,
      certifications: certs,
      template: tmpl(selectedTemplate.value),
      density: dens(selectedDensity.value),
      accentHex: accentColorHex.value,
      showProjects: showProjects.value,
      showCerts: showCerts.value,
      showLanguages: showLanguages.value,
      showOrgSkills: showOrgSkills.value,
      showSummary: showSummary.value,
      jobTitleTarget: jobTitleTarget.value.trim().isEmpty
          ? null
          : jobTitleTarget.value.trim(),
      jobDescriptionSnippet: jobDescriptionSnippet.value.trim().isEmpty
          ? null
          : jobDescriptionSnippet.value.trim(),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  // History & Export
  // ────────────────────────────────────────────────────────────────────
  void saveToHistory() {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final title = '${_safe(fullName.value)} — ${_safe(titleLine.value)}'.trim();
    final snap = _snapshot();
    final doc = ResumeDoc(
      id: id,
      title: title.isEmpty ? 'Resume $id' : title,
      body: previewText.value,
      createdAt: DateTime.now(),
      snapshot: snap,
    );
    history.insert(0, doc);
    _persistHistory();
    SnackbarHelper.success('Saved', 'Resume added to your library.');
  }

  Future<void> openPdfInBrowser() async {
    final path = lastPdfUrl.value;
    if (path.isEmpty) {
      SnackbarHelper.info('No PDF', 'Generate the resume first.');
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

      // Try opening in external app/browser
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!ok) {
        // Fallback to in-app web view
        final okInApp = await launchUrl(url, mode: LaunchMode.inAppWebView);
        if (!okInApp) {
          SnackbarHelper.error('Open failed', 'Could not launch the PDF URL.');
        }
      }
    } catch (e) {
      print(e);
      SnackbarHelper.error('Open failed', 'Could not launch the PDF URL.');
    }
  }

  // ────────────────────────────────────────────────────────────────────
  // Mutators (same as your existing, trimmed for brevity) + persistence
  // ────────────────────────────────────────────────────────────────────
  void setTemplate(ResumeTemplate t) {
    selectedTemplate.value = t;
    _saveDraft();
  }

  void setDensity(ResumeDensity d) {
    selectedDensity.value = d;
    _saveDraft();
  }

  void setAccentHex(String hex6) {
    accentColorHex.value = hex6.replaceAll('#', '').toUpperCase();
    _saveDraft();
  }

  void setSectionToggles(
      {bool? projectsOn,
      bool? certsOn,
      bool? languagesOn,
      bool? orgSkillsOn,
      bool? summaryOn}) {
    if (projectsOn != null) showProjects.value = projectsOn;
    if (certsOn != null) showCerts.value = certsOn;
    if (languagesOn != null) showLanguages.value = languagesOn;
    if (orgSkillsOn != null) showOrgSkills.value = orgSkillsOn;
    if (summaryOn != null) showSummary.value = summaryOn;
    _saveDraft();
  }

  // … keep all your existing add/update/remove list helpers …

  // ────────────────────────────────────────────────────────────────────
  // Persistence (same as your version)
  // ────────────────────────────────────────────────────────────────────
  void _saveDraft() {
    _box.write(_boxKeyDraft, jsonEncode(_snapshot()));
  }

  void _restoreDraft() {
    final raw = _box.read(_boxKeyDraft);
    if (raw == null) return;
    try {
      _applySnapshot(Map<String, dynamic>.from(jsonDecode(raw)));
    } catch (_) {}
  }

  Map<String, dynamic> _snapshot() => {
        'fullName': fullName.value,
        'titleLine': titleLine.value,
        'email': email.value,
        'phone': phone.value,
        'location': location.value,
        'linkedin': linkedin.value,
        'github': github.value,
        'website': website.value,
        'summary': professionalSummary.value,
        'skills': skills.toList(),
        'languages': languages.toList(),
        'orgSkills': orgSkills.toList(),
        'education': education
            .map((e) => {
                  'school': e.school,
                  'degree': e.degree,
                  'field': e.field,
                  'country': e.country,
                  'city': e.city,
                  'start': e.start,
                  'end': e.end,
                })
            .toList(),
        'experience': experience
            .map((e) => {
                  'employer': e.employer,
                  'title': e.title,
                  'city': e.city,
                  'country': e.country,
                  'start': e.start,
                  'end': e.end,
                  'bullets': e.bullets,
                })
            .toList(),
        'projects': projects
            .map((p) => {
                  'name': p.name,
                  'tech': p.tech,
                  'description': p.description,
                  'link': p.link,
                  'bullets': p.bullets,
                })
            .toList(),
        'certifications': certifications
            .map((c) => {
                  'name': c.name,
                  'issuer': c.issuer,
                  'year': c.year,
                })
            .toList(),
        'template': selectedTemplate.value.index,
        'density': selectedDensity.value.index,
        'accentHex': accentColorHex.value,
        'showProjects': showProjects.value,
        'showCerts': showCerts.value,
        'showLanguages': showLanguages.value,
        'showOrgSkills': showOrgSkills.value,
        'showSummary': showSummary.value,
        'preview': previewText.value,
        'jobTitleTarget': jobTitleTarget.value,
        'jobDescriptionSnippet': jobDescriptionSnippet.value,
        'lastPdfUrl': lastPdfUrl.value,
        'lastDocId': lastDocId.value,
      };

  void _applySnapshot(Map<String, dynamic> j) {
    fullName.value = j['fullName'] ?? '';
    titleLine.value = j['titleLine'] ?? '';
    email.value = j['email'] ?? '';
    phone.value = j['phone'] ?? '';
    location.value = j['location'] ?? '';
    linkedin.value = j['linkedin'] ?? '';
    github.value = j['github'] ?? '';
    website.value = j['website'] ?? '';
    professionalSummary.value = j['summary'] ?? '';
    skills.assignAll(List<String>.from(j['skills'] ?? []));
    languages.assignAll(List<String>.from(j['languages'] ?? []));
    orgSkills.assignAll(List<String>.from(j['orgSkills'] ?? []));
    education.assignAll(((j['education'] as List?) ?? []).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return EducationItem(
        school: m['school'] ?? '',
        degree: m['degree'] ?? '',
        field: m['field'] ?? '',
        country: m['country'] ?? '',
        city: m['city'] ?? '',
        start: m['start'] ?? '',
        end: m['end'] ?? '',
      );
    }).toList());
    experience.assignAll(((j['experience'] as List?) ?? []).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return ExperienceItem(
        employer: m['employer'] ?? '',
        title: m['title'] ?? '',
        city: m['city'] ?? '',
        country: m['country'] ?? '',
        start: m['start'] ?? '',
        end: m['end'] ?? '',
        bullets: List<String>.from(m['bullets'] ?? []),
      );
    }).toList());
    projects.assignAll(((j['projects'] as List?) ?? []).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return ProjectItem(
        name: m['name'] ?? '',
        tech: m['tech'] ?? '',
        description: m['description'] ?? '',
        link: m['link'],
        bullets: List<String>.from(m['bullets'] ?? []),
      );
    }).toList());
    certifications.assignAll(((j['certifications'] as List?) ?? []).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return CertificationItem(
          name: m['name'] ?? '',
          issuer: m['issuer'] ?? '',
          year: m['year'] ?? '');
    }).toList());

    selectedTemplate.value = ResumeTemplate.values[
        (j['template'] ?? 2).clamp(0, ResumeTemplate.values.length - 1)];
    selectedDensity.value = ResumeDensity
        .values[(j['density'] ?? 1).clamp(0, ResumeDensity.values.length - 1)];
    accentColorHex.value = (j['accentHex'] ?? '1F6FEB').toString();

    showProjects.value = j['showProjects'] ?? true;
    showCerts.value = j['showCerts'] ?? true;
    showLanguages.value = j['showLanguages'] ?? true;
    showOrgSkills.value = j['showOrgSkills'] ?? true;
    showSummary.value = j['showSummary'] ?? true;

    previewText.value = j['preview'] ?? '';
    jobTitleTarget.value = j['jobTitleTarget'] ?? '';
    jobDescriptionSnippet.value = j['jobDescriptionSnippet'] ?? '';
    lastPdfUrl.value = j['lastPdfUrl'] ?? '';
    lastDocId.value = j['lastDocId'] ?? '';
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
          .map((e) => ResumeDoc.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      history
          .assignAll(list..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    } catch (_) {}
  }

  // Utils
  String _safe(String s) => s.trim();
  int _wordCount(String text) =>
      text.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).length;
}
