// helper class for paging
import '../../controller/skill_courses_controller.dart';
import '../api_client.dart';
import '../api_routes.dart';

class CoursePage {
  final List<Course> items;
  final int total;
  final int page;
  final int limit;
  final bool hasMore;
  CoursePage({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.hasMore,
  });
}

class SkillCoursesApi {
  final ApiClient _c;
  SkillCoursesApi(this._c);

  Future<CoursePage> fetch({
    String? q,
    String? skill,
    String? platform,
    String? level, // 'beginner' | 'intermediate' | 'advanced'
    double? minRating,
    bool onlyFree = false,
    String sortBy = 'relevance', // rating | duration | popularity | newest
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _c.get(ApiRoutes.courses, query: {
      if (q != null && q.isNotEmpty) 'q': q,
      if (skill != null && skill.isNotEmpty) 'skill': skill,
      if (platform != null && platform.isNotEmpty) 'platform': platform,
      if (level != null && level.isNotEmpty) 'level': level,
      if (minRating != null) 'min_rating': minRating,
      if (onlyFree) 'only_free': 1,
      'sort_by': sortBy,
      'page': page,
      'limit': limit,
    });

    final data = res['data'] as Map<String, dynamic>;

    final items = (data['items'] as List? ?? [])
        .map<Course>(
            (e) => Course.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return CoursePage(
      items: items,
      total: (data['total'] as num? ?? items.length).toInt(),
      page: (data['page'] as num? ?? page).toInt(),
      limit: (data['limit'] as num? ?? limit).toInt(),
      hasMore: (data['has_more'] as bool?) ?? (items.length == limit),
    );
  }

  Future<List<String>> fetchSkills() async {
    final res = await _c.get(ApiRoutes.courseSkills);
    return List<String>.from((res['data'] as List?) ?? const []);
  }

  Future<List<String>> fetchPlatforms() async {
    final res = await _c.get(ApiRoutes.coursePlatforms);
    return List<String>.from((res['data'] as List?) ?? const []);
  }
}
