// lib/helper_functions/data/job_api.dart
import '../api_client.dart';
import '../api_routes.dart';
import '../../controller/job_match_controller.dart';

class ApiJobRepository implements JobRepository {
  final ApiClient _c;
  ApiJobRepository(this._c);

  @override
  Future<JobPage> fetchJobs({
    required int page,
    required int pageSize,
    String? roleKey,
    String? query,
    String? location,
    Set<JobType>? types,
    Set<WorkMode>? modes,
    List<String>? includeTags,
  }) async {
    final qs = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
      if (roleKey != null && roleKey.trim().isNotEmpty) 'roleKey': roleKey,
      if (query != null && query.trim().isNotEmpty) 'query': query,
      if (location != null && location.trim().isNotEmpty) 'location': location,
      if (types != null && types.isNotEmpty)
        'types': types.map((e) => e.name).join(','),
      if (modes != null && modes.isNotEmpty)
        'modes': modes.map((e) => e.name).join(','),
      if (includeTags != null && includeTags.isNotEmpty)
        'tags': includeTags.join(','),
    };

    final res = await _c.get(ApiRoutes.jobs, query: qs);
    final data = Map<String, dynamic>.from(res['data'] as Map);
    final items = (data['items'] as List? ?? const [])
        .map((e) => Job.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final hasMore = data['hasMore'] == true;
    return JobPage(items, hasMore);
  }
}
