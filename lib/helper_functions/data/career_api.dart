import '../api_client.dart';
import '../api_routes.dart';
import '../../controller/career_roadmap_controller.dart';

class CareerApi {
  final ApiClient _c;
  CareerApi(this._c);

  Future<List<Career>> fetchAll() async {
    final res = await _c.get(ApiRoutes.roadmapCareers);
    final data = res['data'] as Map<String, dynamic>;
    final list = (data['careers'] as List?) ?? [];
    print(list);
    return list
        .map<Career>(
            (e) => Career.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Career?> fetchOne(String id) async {
    final res = await _c.get('${ApiRoutes.roadmapCareer}/$id');
    if (res['ok'] != true) return null;
    return Career.fromJson(Map<String, dynamic>.from(res['data'] as Map));
  }

  Future<List<String>> fetchCategories() async {
    final res = await _c.get(ApiRoutes.roadmapCategories);
    return List<String>.from((res['data'] as List?) ?? []);
  }
}
