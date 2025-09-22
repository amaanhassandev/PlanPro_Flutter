// lib/helper_functions/data/resume_api.dart
import '../../helper_functions/api_client.dart';

class ResumeEducationDto {
  final String school, degree, field, country, city, start, end;
  ResumeEducationDto({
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
}

class ResumeExperienceDto {
  final String employer, title, city, country, start, end;
  final List<String> bullets;
  ResumeExperienceDto({
    required this.employer,
    required this.title,
    required this.city,
    required this.country,
    required this.start,
    required this.end,
    required this.bullets,
  });
  Map<String, dynamic> toJson() => {
        'employer': employer,
        'title': title,
        'city': city,
        'country': country,
        'start': start,
        'end': end,
        'bullets': bullets,
      };
}

class ResumeProjectDto {
  final String name, tech, description;
  final String? link;
  final List<String> bullets;
  ResumeProjectDto({
    required this.name,
    required this.tech,
    required this.description,
    this.link,
    required this.bullets,
  });
  Map<String, dynamic> toJson() => {
        'name': name,
        'tech': tech,
        'description': description,
        'link': link,
        'bullets': bullets,
      };
}

class ResumeCertificationDto {
  final String name, issuer, year;
  ResumeCertificationDto(
      {required this.name, required this.issuer, required this.year});
  Map<String, dynamic> toJson() => {
        'name': name,
        'issuer': issuer,
        'year': year,
      };
}

class ResumeRequestDto {
  // Personal
  final String fullName,
      titleLine,
      email,
      phone,
      location,
      linkedin,
      github,
      website;

  // Summary & lists
  final String professionalSummary;
  final List<String> skills, languages, orgSkills;

  // Sections
  final List<ResumeEducationDto> education;
  final List<ResumeExperienceDto> experience;
  final List<ResumeProjectDto> projects;
  final List<ResumeCertificationDto> certifications;

  // Config
  final String template; // classic|clean|modern
  final String density; // compact|normal|roomy
  final String accentHex;

  // Toggles
  final bool showProjects, showCerts, showLanguages, showOrgSkills, showSummary;

  // Optional ATS hints
  final String? jobTitleTarget;
  final String? jobDescriptionSnippet;

  ResumeRequestDto({
    required this.fullName,
    required this.titleLine,
    required this.email,
    required this.phone,
    required this.location,
    required this.linkedin,
    required this.github,
    required this.website,
    required this.professionalSummary,
    required this.skills,
    required this.languages,
    required this.orgSkills,
    required this.education,
    required this.experience,
    required this.projects,
    required this.certifications,
    required this.template,
    required this.density,
    required this.accentHex,
    required this.showProjects,
    required this.showCerts,
    required this.showLanguages,
    required this.showOrgSkills,
    required this.showSummary,
    this.jobTitleTarget,
    this.jobDescriptionSnippet,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'titleLine': titleLine,
        'email': email,
        'phone': phone,
        'location': location,
        'linkedin': linkedin,
        'github': github,
        'website': website,
        'professionalSummary': professionalSummary,
        'skills': skills,
        'languages': languages,
        'orgSkills': orgSkills,
        'education': education.map((e) => e.toJson()).toList(),
        'experience': experience.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'certifications': certifications.map((e) => e.toJson()).toList(),
        'template': template,
        'density': density,
        'accentHex': accentHex,
        'showProjects': showProjects,
        'showCerts': showCerts,
        'showLanguages': showLanguages,
        'showOrgSkills': showOrgSkills,
        'showSummary': showSummary,
        if (jobTitleTarget != null) 'jobTitleTarget': jobTitleTarget,
        if (jobDescriptionSnippet != null)
          'jobDescriptionSnippet': jobDescriptionSnippet,
      };
}

class ResumeResultDto {
  final String id, title, previewText, createdAt, pdfUrl;
  ResumeResultDto({
    required this.id,
    required this.title,
    required this.previewText,
    required this.createdAt,
    required this.pdfUrl,
  });
  factory ResumeResultDto.fromJson(Map<String, dynamic> j) => ResumeResultDto(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        previewText: j['previewText'] ?? '',
        createdAt: j['createdAt'] ?? '',
        pdfUrl: j['pdfUrl'] ?? '',
      );
}

class ResumeOptionsDto {
  final List<String> templates;
  final List<String> densities;
  final String accentExample;
  ResumeOptionsDto(
      {required this.templates,
      required this.densities,
      required this.accentExample});
  factory ResumeOptionsDto.fromJson(Map<String, dynamic> j) => ResumeOptionsDto(
        templates: List<String>.from(j['templates'] ?? const []),
        densities: List<String>.from(j['densities'] ?? const []),
        accentExample: j['accentExample'] ?? '1F6FEB',
      );
}

class ResumeApi {
  final ApiClient _client;
  ResumeApi(this._client);

  Future<ResumeOptionsDto> fetchOptions() async {
    // ApiClient.get returns Map<String, dynamic>
    final json = await _client.get('/resume/options');
    if (json['ok'] != true) {
      throw ApiException(500, json['error']?['message'] ?? 'Options failed');
    }
    return ResumeOptionsDto.fromJson(
      Map<String, dynamic>.from(json['data'] ?? {}),
    );
  }

  Future<ResumeResultDto> generate(ResumeRequestDto dto) async {
    // Use post(path, body: ...)
    final json = await _client.post(
      '/resume/generate',
      body: dto.toJson(),
    );
    if (json['ok'] != true) {
      throw ApiException(500, json['error']?['message'] ?? 'Generation failed');
    }
    return ResumeResultDto.fromJson(
      Map<String, dynamic>.from(json['data'] ?? {}),
    );
  }
}
