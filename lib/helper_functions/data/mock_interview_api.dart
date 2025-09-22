// lib/api/mock_interview_api.dart

import 'package:flutter/foundation.dart';

import '../api_client.dart';
import '../api_routes.dart';

class MockInterviewApi {
  final ApiClient _api;
  MockInterviewApi(this._api);

  Future<List<String>> fetchTopicKeys() async {
    final json = await _api.get(ApiRoutes.miTopics);

    // Accept {ok: true, data: [...] } OR {ok: true, data: {topics: [...]}}
    final data = json['data'];
    final List raw = data is List
        ? data
        : (data is Map && data['topics'] is List
            ? data['topics'] as List
            : const []);

    return raw
        .map((e) {
          if (e is String) return e;
          if (e is Map && e['key'] is String) return e['key'] as String;
          return null;
        })
        .whereType<String>()
        .toList();
  }

  Future<List<MiQuestionDto>> fetchQuestions({
    String? topicKey,
    int? count,
    int? offset,
  }) async {
    final json = await _api.get(
      ApiRoutes.miQuestions,
      query: {
        if (topicKey != null && topicKey.isNotEmpty) 'topic': topicKey,
        if (count != null) 'count': count,
        if (offset != null) 'offset': offset,
      },
    );
    final List data = (json['data'] ?? []) as List;
    return data
        .map((e) => MiQuestionDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<MiEvaluationDto> submit({
    String? topicKey,
    MiCandidateDto? candidate,
    required List<MiAnswerDto> answers,
  }) async {
    final body = {
      if (topicKey != null && topicKey.isNotEmpty) 'topic': topicKey,
      if (candidate != null) 'candidate': candidate.toJson(),
      'answers': answers.map((a) => a.toJson()).toList(),
    };

    final json = await _api.post(ApiRoutes.miSubmit, body: body);
    final Map<String, dynamic> data =
        Map<String, dynamic>.from(json['data'] ?? {});
    return MiEvaluationDto.fromJson(data);
  }
}

/// ------------ DTOs (kept local to API layer) --------------

@immutable
class MiQuestionDto {
  final String id;
  final String text;
  final int topic;
  final String? level;
  const MiQuestionDto({
    required this.id,
    required this.text,
    required this.topic,
    this.level,
  });
  factory MiQuestionDto.fromJson(Map<String, dynamic> json) => MiQuestionDto(
        id: json['id'] as String,
        text: json['text'] as String,
        topic: (json['topic'] as num).toInt(),
        level: json['level'] as String?,
      );
}

@immutable
class MiAnswerDto {
  final String questionId;
  final String answer;
  const MiAnswerDto({required this.questionId, required this.answer});
  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'answer': answer,
      };
}

@immutable
class MiCandidateDto {
  final String? name;
  final int? years;
  final String? role;
  final Map<String, dynamic>? extra;
  const MiCandidateDto({this.name, this.years, this.role, this.extra});
  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (years != null) 'years': years,
        if (role != null) 'role': role,
        ...?extra,
      };
}

@immutable
class MiQuestionFeedbackDto {
  final String id;
  final int score; // 1..5
  final List<String> strengths;
  final List<String> improvements;
  final String feedback;
  const MiQuestionFeedbackDto({
    required this.id,
    required this.score,
    required this.strengths,
    required this.improvements,
    required this.feedback,
  });
  factory MiQuestionFeedbackDto.fromJson(Map<String, dynamic> json) =>
      MiQuestionFeedbackDto(
        id: json['id'] as String,
        score: (json['score'] as num).toInt(),
        strengths: (json['strengths'] as List? ?? const [])
            .whereType<String>()
            .toList(),
        improvements: (json['improvements'] as List? ?? const [])
            .whereType<String>()
            .toList(),
        feedback: (json['feedback'] as String?) ?? '',
      );
}

@immutable
class MiEvaluationDto {
  final int overallScore; // 0..100
  final String summary;
  final List<MiQuestionFeedbackDto> questions;
  const MiEvaluationDto({
    required this.overallScore,
    required this.summary,
    required this.questions,
  });
  factory MiEvaluationDto.fromJson(Map<String, dynamic> json) =>
      MiEvaluationDto(
        overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
        summary: (json['summary'] as String?) ?? '',
        questions: (json['questions'] as List? ?? const [])
            .map((e) =>
                MiQuestionFeedbackDto.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
