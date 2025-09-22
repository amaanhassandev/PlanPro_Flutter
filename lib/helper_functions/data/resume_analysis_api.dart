// lib/api/resume_analysis_api.dart
import 'dart:convert';
import 'dart:io';

import '../api_client.dart';

class ResumeAnalysisApi {
  final ApiClient _client;
  ResumeAnalysisApi(this._client);

  /// Optional helper: fetch default role->keywords map (if you show them in UI)
  Future<Map<String, List<String>>> fetchOptions() async {
    final map = await _client.get('/resume-analysis/options');
    if (map['ok'] != true) {
      throw Exception(map['error']?['message'] ?? 'Options failed');
    }
    final data = Map<String, dynamic>.from(map['data'] ?? {});
    return data.map((k, v) => MapEntry(k, List<String>.from(v ?? [])));
  }

  /// Upload a PDF/DOCX + role + customKeywords. Returns server "data" map.
  Future<Map<String, dynamic>> analyze({
    required File file,
    required String role,
    List<String>? customKeywords,
  }) async {
    final body = await _client.postMultipart(
      '/resume-analysis/analyze',
      fields: {
        'role': role,
        if (customKeywords != null)
          'customKeywords': jsonEncode(customKeywords),
      },
      files: {
        'file': file.path,
      },
    );
    if (body['ok'] != true) {
      final msg = body['error']?['message'] ?? 'Analysis failed';
      throw Exception(msg);
    }
    return Map<String, dynamic>.from(body['data'] ?? {});
  }
}
