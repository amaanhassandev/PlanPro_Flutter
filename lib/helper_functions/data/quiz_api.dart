import '../api_client.dart';
import '../../controller/quiz_controller.dart';
import '../api_routes.dart'; // uses QuizQuestion & QuizCategory

class QuizApi {
  final ApiClient _c;
  QuizApi(this._c);

  Future<List<QuizQuestion>> fetchQuestions({
    QuizCategory? category,
    int? limit,
    bool shuffle = true,
  }) async {
    final res = await _c.get(
      ApiRoutes.quizQuestions,
      query: {
        if (category != null) 'category': category.name,
        if (limit != null) 'limit': limit,
        'shuffle': shuffle ? 1 : 0,
      },
    );

    final items = (res['data']['items'] as List?) ?? [];
    return items.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      final catName = (m['category'] as String?) ?? 'software';
      final cat = QuizCategory.values.byName(catName);
      return QuizQuestion(
        id: m['id'] as String,
        category: cat,
        question: m['question'] as String,
        options: List<String>.from(m['options'] as List),
      );
    }).toList();
  }

  Future<Map<String, dynamic>> submitScore(List<QuizQuestion> answered) async {
    final answers = [
      for (final q in answered)
        if (q.answerIndex != null) {"id": q.id, "index": q.answerIndex}
    ];
    final res = await _c.post(ApiRoutes.quizScore, body: {"answers": answers});
    return Map<String, dynamic>.from(res['data'] as Map);
  }
}
