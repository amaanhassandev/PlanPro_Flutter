import '../../controller/daily_tips_controller.dart';
import '../api_client.dart';
import '../api_routes.dart';

class TipsApi {
  final ApiClient _api;
  TipsApi(this._api);

  Future<List<Tip>> fetchAll({TipCategory? category}) async {
    final json = await _api.get(
      ApiRoutes.tips,
      query: {if (category != null) 'category': category.camelCaseKey},
    );
    final List data = (json['data'] ?? []) as List;
    return data.map((e) => Tip.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<Tip?> random({TipCategory? category, String? excludeId}) async {
    final json = await _api.get(
      ApiRoutes.randomTip,
      query: {
        if (category != null) 'category': category.camelCaseKey,
        if (excludeId != null) 'exclude': excludeId,
      },
    );
    final map = (json['data'] ?? {}) as Map<String, dynamic>;
    if (map.isEmpty) return null;
    return Tip.fromJson(map);
  }
}

/// Helper you already used: map enum to backend keys.
extension TipCatKey on TipCategory {
  String get camelCaseKey {
    switch (this) {
      case TipCategory.resume:
        return 'resume';
      case TipCategory.interview:
        return 'interview';
      case TipCategory.linkedin:
        return 'linkedin';
      case TipCategory.jobSearch:
        return 'jobSearch';
      case TipCategory.networking:
        return 'networking';
      case TipCategory.salary:
        return 'salary';
      case TipCategory.portfolio:
        return 'portfolio';
      case TipCategory.growth:
        return 'growth';
      case TipCategory.mindset:
        return 'mindset';
      case TipCategory.productivity:
        return 'productivity';
      case TipCategory.remoteWork:
        return 'remoteWork';
      case TipCategory.communication:
        return 'communication';
      case TipCategory.leadership:
        return 'leadership';
      case TipCategory.wellbeing:
        return 'wellbeing';
      case TipCategory.timeManagement:
        return 'timeManagement';
      case TipCategory.coding:
        return 'coding';
      case TipCategory.devOps:
        return 'devOps';
      case TipCategory.design:
        return 'design';
      case TipCategory.dataScience:
        return 'dataScience';
      case TipCategory.aiMl:
        return 'ai-ml';
      case TipCategory.security:
        return 'security';
      case TipCategory.compliance:
        return 'compliance';
      case TipCategory.entrepreneurship:
        return 'entrepreneurship';
      case TipCategory.marketing:
        return 'marketing';
      case TipCategory.sales:
        return 'sales';
      case TipCategory.customerSuccess:
        return 'customerSuccess';
      case TipCategory.publicSpeaking:
        return 'publicSpeaking';
      case TipCategory.writing:
        return 'writing';
      case TipCategory.learning:
        return 'learning';
      case TipCategory.finance:
        return 'finance';
      case TipCategory.legal:
        return 'legal';
      case TipCategory.operations:
        return 'operations';
      case TipCategory.projectManagement:
        return 'projectManagement';
      case TipCategory.productManagement:
        return 'productManagement';
      case TipCategory.qaTesting:
        return 'qa-testing';
      case TipCategory.research:
        return 'research';
      case TipCategory.documentation:
        return 'documentation';
      case TipCategory.mentorship:
        return 'mentorship';
      case TipCategory.community:
        return 'community';
      case TipCategory.ethicalTech:
        return 'ethicalTech';
    }
  }
}
