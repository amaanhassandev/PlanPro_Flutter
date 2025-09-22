// lib/helper_functions/data/interview_api.dart
import '../api_client.dart';
import '../api_routes.dart';

enum PrepDifficulty { easy, medium, hard }

enum ResourceType { article, video, checklist }

PrepDifficulty difficultyFrom(dynamic v) {
  if (v is String) {
    switch (v) {
      case 'easy':
        return PrepDifficulty.easy;
      case 'medium':
        return PrepDifficulty.medium;
      case 'hard':
        return PrepDifficulty.hard;
    }
  } else if (v is num) {
    final i = v.toInt().clamp(0, 2);
    return PrepDifficulty.values[i];
  }
  return PrepDifficulty.easy;
}

ResourceType resourceTypeFrom(dynamic v) {
  if (v is String) {
    switch (v) {
      case 'article':
        return ResourceType.article;
      case 'video':
        return ResourceType.video;
      case 'checklist':
        return ResourceType.checklist;
    }
  } else if (v is num) {
    final i = v.toInt().clamp(0, 2);
    return ResourceType.values[i];
  }
  return ResourceType.article;
}

class PrepTopic {
  final String id;
  final String title;
  final String description;
  PrepTopic({required this.id, required this.title, required this.description});

  factory PrepTopic.fromJson(Map<String, dynamic> j) => PrepTopic(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
      );
}

class PrepResource {
  final String id;
  final String title;
  final ResourceType type;
  final String url;
  final int durationMin;
  final String source;
  final List<String> roleKeys;
  final List<String> topicIds;
  final PrepDifficulty difficulty;
  final String summary;

  PrepResource({
    required this.id,
    required this.title,
    required this.type,
    required this.url,
    required this.durationMin,
    required this.source,
    required this.roleKeys,
    required this.topicIds,
    required this.difficulty,
    required this.summary,
  });

  factory PrepResource.fromJson(Map<String, dynamic> j) => PrepResource(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        type: resourceTypeFrom(j['type']),
        url: j['url'] ?? '',
        durationMin: (j['durationMin'] ?? 0) is num
            ? (j['durationMin'] as num).toInt()
            : 0,
        source: j['source'] ?? '',
        roleKeys: List<String>.from((j['roleKeys'] as List?) ?? const []),
        topicIds: List<String>.from((j['topicIds'] as List?) ?? const []),
        difficulty: difficultyFrom(j['difficulty']),
        summary: j['summary'] ?? '',
      );
}

class PrepTip {
  final String id;
  final String text;
  final String? link;
  final List<String> topicIds;

  PrepTip(
      {required this.id,
      required this.text,
      this.link,
      this.topicIds = const []});

  factory PrepTip.fromJson(Map<String, dynamic> j) => PrepTip(
        id: j['id'] ?? '',
        text: j['text'] ?? '',
        link: j['link'],
        topicIds: List<String>.from((j['topicIds'] as List?) ?? const []),
      );
}

class InterviewApi {
  final ApiClient _c;
  InterviewApi(this._c);

  Future<List<PrepTopic>> fetchTopics() async {
    final res = await _c.get(ApiRoutes.interviewTopics);
    final items = (res['data']['items'] as List?) ?? [];
    return items
        .map((e) => PrepTopic.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    // version available at res['data']['version'] if needed
  }

  Future<Map<String, dynamic>> fetchResources({
    String? roleKey,
    String? query,
    Set<PrepDifficulty>? difficulties,
    Set<String>? topics,
    int page = 0,
    int pageSize = 30,
  }) async {
    final res = await _c.get(
      ApiRoutes.interviewResources,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (roleKey != null && roleKey.isNotEmpty) 'roleKey': roleKey,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (difficulties != null && difficulties.isNotEmpty)
          'difficulties': difficulties.map((e) => e.name).join(','),
        if (topics != null && topics.isNotEmpty) 'topics': topics.join(','),
      },
    );

    final data = res['data'] as Map;
    final items = (data['items'] as List?) ?? [];
    final hasMore = (data['hasMore'] as bool?) ?? false;

    final parsed = items
        .map((e) => PrepResource.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return {'items': parsed, 'hasMore': hasMore, 'version': data['version']};
  }

  Future<List<PrepTip>> fetchTips({
    String? query,
    Set<String>? topics,
    int? limit,
  }) async {
    final res = await _c.get(
      ApiRoutes.interviewTips,
      query: {
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (topics != null && topics.isNotEmpty) 'topics': topics.join(','),
        if (limit != null) 'limit': limit,
      },
    );
    final items = (res['data']['items'] as List?) ?? [];
    return items
        .map((e) => PrepTip.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
