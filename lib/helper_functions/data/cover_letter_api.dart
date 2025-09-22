import 'package:flutter/foundation.dart';

import '../api_client.dart';
import '../api_routes.dart';

@immutable
class CoverLetterGenRequest {
  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;
  final String applicantLocation;
  final String todayDate;
  final String hiringManager;

  final String jobTitle;
  final String companyName;
  final String skillsCSV;
  final String experienceSummary;
  final List<String> achievements;
  final String jobDescriptionSnippet;

  final String
      tone; // professional | enthusiastic | friendly | confident | concise
  final String length; // short | medium | long
  final String language; // english | france | germany
  final int templateIndex;

  const CoverLetterGenRequest({
    this.applicantName = '',
    this.applicantEmail = '',
    this.applicantPhone = '',
    this.applicantLocation = '',
    this.todayDate = '',
    this.hiringManager = '',
    required this.jobTitle,
    required this.companyName,
    required this.skillsCSV,
    required this.experienceSummary,
    this.achievements = const [],
    this.jobDescriptionSnippet = '',
    required this.tone,
    required this.length,
    required this.language,
    required this.templateIndex,
  });

  Map<String, dynamic> toJson() => {
        'applicantName': applicantName,
        'applicantEmail': applicantEmail,
        'applicantPhone': applicantPhone,
        'applicantLocation': applicantLocation,
        'todayDate': todayDate,
        'hiringManager': hiringManager,
        'jobTitle': jobTitle,
        'companyName': companyName,
        'skillsCSV': skillsCSV,
        'experienceSummary': experienceSummary,
        'achievements': achievements,
        'jobDescriptionSnippet': jobDescriptionSnippet,
        'tone': tone,
        'length': length,
        'language': language,
        'template': templateIndex,
      };
}

class CoverLetterGenResponse {
  final String id;
  final String title;
  final String body;
  final String createdAt;
  final String company;
  final String role;
  final String pdfUrl;

  CoverLetterGenResponse({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.company,
    required this.role,
    required this.pdfUrl,
  });

  factory CoverLetterGenResponse.fromJson(Map<String, dynamic> j) {
    return CoverLetterGenResponse(
      id: j['id'] ?? '',
      title: j['title'] ?? '',
      body: j['body'] ?? '',
      createdAt: j['createdAt'] ?? '',
      company: j['company'] ?? '',
      role: j['role'] ?? '',
      pdfUrl: j['pdfUrl'] ?? '',
    );
  }
}

class CoverLetterApi {
  final ApiClient _api;
  CoverLetterApi(this._api);

  Future<CoverLetterGenResponse> generate(CoverLetterGenRequest req) async {
    final json = await _api.post(ApiRoutes.clGenerate, body: req.toJson());
    final data = Map<String, dynamic>.from(json['data'] ?? {});
    return CoverLetterGenResponse.fromJson(data);
  }
}
