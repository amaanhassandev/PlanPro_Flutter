import 'dart:math';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../helper_functions/api_client.dart';
import '../helper_functions/data/tips_api.dart';
import '../helper_functions/snackbar_helper.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Model & Category
/// ─────────────────────────────────────────────────────────────────────────

enum TipCategory {
  resume,
  interview,
  linkedin,
  jobSearch,
  networking,
  salary,
  portfolio,
  growth,
  mindset,
  productivity,
  remoteWork,
  communication,
  leadership,
  wellbeing,
  timeManagement,
  coding,
  devOps,
  design,
  dataScience,
  aiMl,
  security,
  compliance,
  entrepreneurship,
  marketing,
  sales,
  customerSuccess,
  publicSpeaking,
  writing,
  learning,
  finance,
  legal,
  operations,
  projectManagement,
  productManagement,
  qaTesting,
  research,
  documentation,
  mentorship,
  community,
  ethicalTech,
}

String tipCategoryLabel(TipCategory c) {
  switch (c) {
    case TipCategory.resume:
      return 'Resume';
    case TipCategory.interview:
      return 'Interview';
    case TipCategory.linkedin:
      return 'LinkedIn';
    case TipCategory.jobSearch:
      return 'Job search';
    case TipCategory.networking:
      return 'Networking';
    case TipCategory.salary:
      return 'Salary';
    case TipCategory.portfolio:
      return 'Portfolio';
    case TipCategory.growth:
      return 'Growth';
    case TipCategory.mindset:
      return 'Mindset';
    case TipCategory.productivity:
      return 'Productivity';
    case TipCategory.remoteWork:
      return 'Remote work';
    case TipCategory.communication:
      return 'Communication';
    case TipCategory.leadership:
      return 'Leadership';
    case TipCategory.wellbeing:
      return 'Wellbeing';
    case TipCategory.timeManagement:
      return 'Time management';
    case TipCategory.coding:
      return 'Coding';
    case TipCategory.devOps:
      return 'DevOps';
    case TipCategory.design:
      return 'Design';
    case TipCategory.dataScience:
      return 'Data Science';
    case TipCategory.aiMl:
      return 'AI / ML';
    case TipCategory.security:
      return 'Security';
    case TipCategory.compliance:
      return 'Compliance';
    case TipCategory.entrepreneurship:
      return 'Entrepreneurship';
    case TipCategory.marketing:
      return 'Marketing';
    case TipCategory.sales:
      return 'Sales';
    case TipCategory.customerSuccess:
      return 'Customer Success';
    case TipCategory.publicSpeaking:
      return 'Public Speaking';
    case TipCategory.writing:
      return 'Writing';
    case TipCategory.learning:
      return 'Learning';
    case TipCategory.finance:
      return 'Finance';
    case TipCategory.legal:
      return 'Legal';
    case TipCategory.operations:
      return 'Operations';
    case TipCategory.projectManagement:
      return 'Project Management';
    case TipCategory.productManagement:
      return 'Product Management';
    case TipCategory.qaTesting:
      return 'QA / Testing';
    case TipCategory.research:
      return 'Research';
    case TipCategory.documentation:
      return 'Documentation';
    case TipCategory.mentorship:
      return 'Mentorship';
    case TipCategory.community:
      return 'Community';
    case TipCategory.ethicalTech:
      return 'Ethical Tech';
  }
}

class Tip {
  final String id;
  final String text;
  final TipCategory category;
  final String? source; // optional (e.g., link, attribution)

  Tip({
    required this.id,
    required this.text,
    required this.category,
    this.source,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'category': category.index,
        'source': source,
      };

  static Tip fromJson(Map<String, dynamic> j) => Tip(
        id: j['id'] as String,
        text: j['text'] as String,
        category: TipCategory.values[(j['category'] as int?) ?? 0],
        source: j['source'] as String?,
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────

class DailyTipsController extends GetxController {
  static const _boxKeyFav = 'dailytips::favorites';
  static const _boxKeyLast = 'dailytips::lasttip';
  static const _boxKeyHist = 'dailytips::history';
  static const _boxKeyCat = 'dailytips::selectedCategory';

  // inside controller:
  late final TipsApi _tipsApi;

  final _box = GetStorage();
  final _rng = Random();

  /// All tips (seeded locally; you can replace with backend later)
  final RxList<Tip> library = <Tip>[].obs;

  /// Current filter (null = All)
  final Rxn<TipCategory> selectedCategory = Rxn<TipCategory>();

  /// Current tip
  final Rxn<Tip> currentTip = Rxn<Tip>();

  /// Favorites (tip ids)
  final RxSet<String> favorites = <String>{}.obs;

  /// Recent history (latest first, max 30)
  final RxList<Tip> history = <Tip>[].obs;

  /// UI flags
  final RxBool isLoading = false.obs;

  // Computed
  int get totalTips => library.length;
  int get favCount => favorites.length;

  /// Matched pool under current filter
  List<Tip> get _pool {
    final cat = selectedCategory.value;
    if (cat == null) return library;
    return library.where((t) => t.category == cat).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _tipsApi = TipsApi(ApiClient());
    _loadFromBackend();
    _restoreState();
    // If no current tip, generate one immediately
    if (currentTip.value == null) {
      nextTip(notify: false);
    }
  }

  /// Change category (null = All)
  void setCategory(TipCategory? cat) {
    selectedCategory.value = cat;
    _box.write(_boxKeyCat, cat?.index);
    // When category changes, pick a new tip from that pool.
    nextTip();
  }

  /// Pick next random tip (avoid immediate repeat)
  void nextTip({bool notify = true}) {
    if (_pool.isEmpty) {
      //SnackbarHelper.info('No tips', 'Nothing available for this filter.');
      return;
    }
    isLoading.value = true;
    try {
      final currentId = currentTip.value?.id;
      // Try a few times to avoid same tip back-to-back
      Tip pick;
      for (int i = 0; i < 6; i++) {
        pick = _pool[_rng.nextInt(_pool.length)];
        if (pick.id != currentId) {
          currentTip.value = pick;
          _pushHistory(pick);
          _saveLastTip(pick);
          if (notify) {
            SnackbarHelper.success(
                'New tip', 'Here’s something useful for you.');
          }
          isLoading.value = false;
          return;
        }
      }
      // Fallback: keep whatever we picked last
      currentTip.value = _pool.first;
      _pushHistory(_pool.first);
      _saveLastTip(_pool.first);
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle favorite for current tip (or any tip)
  void toggleFavorite(Tip tip) {
    if (favorites.contains(tip.id)) {
      favorites.remove(tip.id);
      SnackbarHelper.info('Removed', 'Tip removed from favorites.');
    } else {
      favorites.add(tip.id);
      SnackbarHelper.success('Saved', 'Tip added to favorites.');
    }
    _persistFavorites();
  }

  bool isFavorite(Tip tip) => favorites.contains(tip.id);

  /// Manual refresh (future: fetch from backend)
  Future<void> refreshTips() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 350));
    // For now just reshuffle logic by picking a new tip
    nextTip(notify: false);
    isLoading.value = false;
    SnackbarHelper.info('Refreshed', 'Tips are up to date.');
  }

  /// Utility to share/copy string text
  String shareText() => currentTip.value?.text ?? 'No tip selected yet.';

  // ───────────────────────────────────────────────────────────────────────
  // Persistence
  // ───────────────────────────────────────────────────────────────────────

  void _persistFavorites() {
    _box.write(_boxKeyFav, favorites.toList());
  }

  void _saveLastTip(Tip tip) {
    _box.write(_boxKeyLast, tip.toJson());
    _persistHistory();
  }

  void _persistHistory() {
    final arr = history.take(30).map((t) => t.toJson()).toList();
    _box.write(_boxKeyHist, arr);
  }

  void _restoreState() {
    // favorites
    final favRaw = _box.read(_boxKeyFav);
    if (favRaw is List) {
      favorites.addAll(favRaw.map((e) => e.toString()));
    }
    // last tip
    final lastRaw = _box.read(_boxKeyLast);
    if (lastRaw is Map) {
      try {
        final tip = Tip.fromJson(Map<String, dynamic>.from(lastRaw));
        // Keep only if still exists in library
        if (library.any((t) => t.id == tip.id)) {
          currentTip.value = library.firstWhere((t) => t.id == tip.id);
        }
      } catch (_) {}
    }
    // category
    final catIdx = _box.read(_boxKeyCat);
    if (catIdx is int && catIdx >= 0 && catIdx < TipCategory.values.length) {
      selectedCategory.value = TipCategory.values[catIdx];
    }
    // history
    final histRaw = _box.read(_boxKeyHist);
    if (histRaw is List) {
      try {
        final list = histRaw
            .map((e) => Tip.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        // Only keep those still present in library
        final filtered = list.where((h) => library.any((t) => t.id == h.id));
        history.assignAll(filtered.take(30));
      } catch (_) {}
    }
  }

  void _pushHistory(Tip tip) {
    history.removeWhere((t) => t.id == tip.id);
    history.insert(0, tip);
    if (history.length > 30) history.removeLast();
  }

  // ───────────────────────────────────────────────────────────────────────
  // Seed data (edit freely; add more later or from backend)
  // ───────────────────────────────────────────────────────────────────────
  Future<void> _loadFromBackend() async {
    isLoading.value = true;
    try {
      final tips = await _tipsApi.fetchAll(category: selectedCategory.value);
      if (tips.isNotEmpty) {
        library.assignAll(tips);
      }
    } catch (e) {
      // Defer to after the first frame to avoid "visitChildElements during build"

      // _seedLibrary();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> nextTipFromBackend({bool notify = true}) async {
    isLoading.value = true;
    try {
      final tip = await _tipsApi.random(
        category: selectedCategory.value,
        excludeId: currentTip.value?.id,
      );
      if (tip != null) {
        currentTip.value = tip;
        _pushHistory(tip);
        _saveLastTip(tip);
        if (notify) {
          SnackbarHelper.success('New tip', 'Here’s something useful for you.');
        }
        return;
      }
    } catch (_) {
      // fall back to client-side
    } finally {
      isLoading.value = false;
    }
    nextTip(notify: notify); // fallback
  }
}
