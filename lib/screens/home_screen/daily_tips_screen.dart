import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controller/daily_tips_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart'; // fun header bg
import '../../helper_functions/snackbar_helper.dart'; // snack helpers

class DailyTipsScreen extends StatefulWidget {
  DailyTipsScreen({super.key});

  @override
  State<DailyTipsScreen> createState() => _DailyTipsScreenState();
}

class _DailyTipsScreenState extends State<DailyTipsScreen> {
  late final DailyTipsController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(DailyTipsController());
  }

  @override
  Widget build(BuildContext context) {
    const headerH = 280.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: c.refreshTips,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Gradient Header ────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                height: headerH,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, Color(0xFF3D8BFF)],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(22)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    )
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ShapeBackdrop(seed: 88),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row: Back + Title + History
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => Get.back(),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'Daily Tips',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'History',
                                  onPressed: () => _openHistorySheet(context),
                                  icon: const Icon(
                                    Icons.history_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // Category chips
                            const _CategoryChips(),

                            const SizedBox(height: 10),

                            // Chips + Compact Ring in Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left: Expandable chips
                                Expanded(
                                  child: Obx(() {
                                    final total = c.totalTips;
                                    final favs = c.favCount;
                                    return Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        _HeaderChip('$total tips'),
                                        _HeaderChip('$favs favorites'),
                                        const _HeaderChip(
                                            'Actionable • ATS-friendly'),
                                      ],
                                    );
                                  }),
                                ),

                                const SizedBox(width: 8),

                                // Right: Compact ring
                                const _CompactRing(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Tip card ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Obx(() {
                    final tip = c.currentTip.value;
                    if (tip == null) {
                      return _EmptyState(onTap: c.nextTip);
                    }
                    final fav = c.isFavorite(tip);
                    return _TipCard(
                      tip: tip,
                      isFav: fav,
                      onToggleFav: () => c.toggleFavorite(tip),
                      onCopy: () async {
                        await Clipboard.setData(ClipboardData(text: tip.text));
                        SnackbarHelper.success(
                            'Copied', 'Tip copied to clipboard.');
                      },
                    );
                  }),
                ),
              ),
            ),

            // ── Footer actions (Next / Share / Save) ──────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final txt = c.shareText();
                            await Clipboard.setData(ClipboardData(text: txt));
                            SnackbarHelper.info(
                                'Copied', 'Tip ready to share.');
                          },
                          icon: const Icon(Icons.share_rounded),
                          label: const Text('Share'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Obx(() => ElevatedButton.icon(
                              onPressed:
                                  c.isLoading.value ? null : () => c.nextTip(),
                              icon: c.isLoading.value
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                    ),
                              label: Text(c.isLoading.value
                                  ? 'Refreshing…'
                                  : 'Another tip'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                            )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom sheet: history list
  void _openHistorySheet(BuildContext context) {
    final c = Get.find<DailyTipsController>();
    showModalBottomSheet(
      context: context, // ← use the context passed in
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Obx(() {
            final items = c.history;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Recent tips',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No history yet.', style: AppText.muted),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final t = items[i];
                          return ListTile(
                            leading: const Icon(Icons.tips_and_updates_outlined,
                                color: AppColors.primary),
                            title: Text(t.text,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(tipCategoryLabel(t.category),
                                style: AppText.muted),
                            onTap: () {
                              c.currentTip.value = t;
                              Navigator.pop(
                                  sheetCtx); // ← pop using sheet context
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Header bits
/// ─────────────────────────────────────────────────────────────────────────

class _HeaderChip extends StatelessWidget {
  const _HeaderChip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CompactRing extends StatelessWidget {
  const _CompactRing();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DailyTipsController>();
    return Obx(() {
      final favs = c.favCount;
      return Container(
        width: 110,
        height: 110,
        margin: const EdgeInsets.only(right: 6, bottom: 6),
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x44FFFFFF)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_outline, color: Colors.white),
            const SizedBox(height: 6),
            Text('$favs favorites',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
            const Text('Keep learning',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      );
    });
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Category chips (horizontal scroll)
/// ─────────────────────────────────────────────────────────────────────────

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DailyTipsController>();
    final cats = TipCategory.values;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(right: 6),
      child: Obx(() {
        final selected = c.selectedCategory.value;
        return Row(
          children: [
            _CatChip(
              label: 'All',
              active: selected == null,
              onTap: () => c.setCategory(null),
            ),
            for (final cat in cats)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _CatChip(
                  label: tipCategoryLabel(cat),
                  active: selected == cat,
                  onTap: () => c.setCategory(cat),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip(
      {required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border:
              Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: active ? AppColors.primary : Colors.black87,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Tip card
/// ─────────────────────────────────────────────────────────────────────────

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.tip,
    required this.isFav,
    required this.onToggleFav,
    required this.onCopy,
  });

  final Tip tip;
  final bool isFav;
  final VoidCallback onToggleFav;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgCard,
      elevation: 10,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon bubble
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withOpacity(.3)),
              ),
              child: const Icon(Icons.tips_and_updates_rounded,
                  color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category line
                  Row(
                    children: [
                      _Badge(label: tipCategoryLabel(tip.category)),
                      const Spacer(),
                      IconButton(
                        tooltip: isFav ? 'Remove favorite' : 'Add to favorites',
                        onPressed: onToggleFav,
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav
                              ? const Color(0xFFE11D48)
                              : AppColors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy',
                        onPressed: onCopy,
                        icon: const Icon(Icons.copy_all_rounded,
                            color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.text,
                    style: AppText.body.copyWith(
                      fontSize: 18,
                      height: 1.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if ((tip.source ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Source: ${tip.source!}', style: AppText.muted),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Empty placeholder
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.primary),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'No tip yet. Tap for a useful career tip!',
              style: AppText.body,
            ),
          ),
          TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Get tip'),
          ),
        ],
      ),
    );
  }
}
