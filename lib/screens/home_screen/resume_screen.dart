import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controller/resume_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';
import '../../helper_functions/snackbar_helper.dart';

class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  final ResumeController c = Get.put(ResumeController());

  // Accent hex field
  final _accentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _accentCtrl.text = c.accentColorHex.value;
    _accentCtrl.addListener(() {
      final v = _accentCtrl.text.replaceAll('#', '');
      if (v.length <= 6) {
        c.setAccentHex(v);
      }
    });
  }

  @override
  void dispose() {
    _accentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const headerH = 260.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: RefreshIndicator(
        onRefresh: () async =>
            Future.delayed(const Duration(milliseconds: 350)),
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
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
                        offset: Offset(0, 6))
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ShapeBackdrop(seed: 89),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Obx(() {
                                final name = c.fullName.value.trim().isEmpty
                                    ? '[Your Name]'
                                    : c.fullName.value.trim();
                                final title = c.titleLine.value.trim();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () => Get.back(),
                                          icon: const Icon(
                                              Icons.arrow_back_ios_new_rounded,
                                              color: Colors.white),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text('Resume',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800)),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900)),
                                    if (title.isNotEmpty)
                                      Text(title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14)),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: const [
                                        _HeaderChip('1-page friendly'),
                                        _HeaderChip('ATS-ready'),
                                        _HeaderChip('Modern templates'),
                                      ],
                                    ),
                                  ],
                                );
                              }),
                            ),
                            Obx(() => _MiniStats(words: c.wordCount, pages: 1)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Config card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Material(
                    color: AppColors.bgCard,
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _SectionTitle('Layout & appearance'),
                          const SizedBox(height: 10),
                          // Template + Density
                          _ResponsiveRow(children: [
                            _Field(Obx(() => InputDecorator(
                                  decoration: _input('Template',
                                      Icons.view_compact_alt_rounded),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: -6,
                                    children: ResumeTemplate.values.map((t) {
                                      final active =
                                          c.selectedTemplate.value == t;
                                      return ChoiceChip(
                                        label: Text(resumeTemplateLabel(t)),
                                        selected: active,
                                        onSelected: (_) => c.setTemplate(t),
                                        selectedColor: AppColors.primarySoft,
                                        labelStyle: TextStyle(
                                          color: active
                                              ? AppColors.primary
                                              : Colors.black87,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        shape: StadiumBorder(
                                          side: BorderSide(
                                              color: active
                                                  ? AppColors.primary
                                                  : AppColors.border),
                                        ),
                                        backgroundColor: Colors.white,
                                      );
                                    }).toList(),
                                  ),
                                ))),
                            _Field(Obx(() {
                              final density = c.selectedDensity.value;
                              return InputDecorator(
                                decoration: _input(
                                    'Density', Icons.format_line_spacing),
                                child: Row(
                                  children: ResumeDensity.values.map((d) {
                                    final selected = d == density;
                                    return Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8.0),
                                        child: InkWell(
                                          onTap: () => c.setDensity(d),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 12),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? AppColors.successBg
                                                  : Colors.white,
                                              border: Border.all(
                                                  color: selected
                                                      ? AppColors.success
                                                      : AppColors.border),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(resumeDensityLabel(d),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: selected
                                                      ? AppColors.success
                                                      : Colors.black87,
                                                )),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              );
                            })),
                          ]),
                          // Accent & section toggles
                          _ResponsiveRow(children: [
                            _Field(TextField(
                              controller: _accentCtrl,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[A-Fa-f0-9#]'))
                              ],
                              decoration: _input(
                                  'Accent color (HEX, e.g. #1F6FEB)',
                                  Icons.color_lens_outlined),
                            )),
                            _Field(Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Obx(() {
                                final hex =
                                    c.accentColorHex.value.padLeft(6, '0');
                                Color color;
                                try {
                                  color = Color(int.parse('0xFF$hex'));
                                } catch (_) {
                                  color = AppColors.primary;
                                }
                                return Row(
                                  children: [
                                    const Icon(Icons.palette_outlined),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text('#${hex.toUpperCase()}',
                                            style: AppText.bodyBold)),
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(8),
                                        border:
                                            Border.all(color: AppColors.border),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            )),
                          ]),

                          const SizedBox(height: 16),
                          _Divider(),

                          _SectionTitle('Sections'),
                          const SizedBox(height: 8),
                          Column(
                            children: [
                              _toggle('Professional Summary', c.showSummary,
                                  (v) => c.setSectionToggles(summaryOn: v)),
                              _toggle('Projects', c.showProjects,
                                  (v) => c.setSectionToggles(projectsOn: v)),
                              _toggle('Certifications', c.showCerts,
                                  (v) => c.setSectionToggles(certsOn: v)),
                              _toggle('Languages', c.showLanguages,
                                  (v) => c.setSectionToggles(languagesOn: v)),
                              _toggle('Organisational Skills', c.showOrgSkills,
                                  (v) => c.setSectionToggles(orgSkillsOn: v)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Build actions row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          c.previewText.value = '';
                          SnackbarHelper.info('Cleared', 'Preview cleared.');
                        },
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: const Text('Clear preview'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Obx(() => ElevatedButton.icon(
                            onPressed: c.isGenerating.value
                                ? null
                                : () => c.generatePreview(),
                            icon: c.isGenerating.value
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Icon(
                                    Icons.auto_fix_high_rounded,
                                    color: Colors.white,
                                  ),
                            label: Text(c.isGenerating.value
                                ? 'Building…'
                                : 'Build preview'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          )),
                    ),
                  ],
                ),
              ),
            ),

            // Preview
            SliverToBoxAdapter(
              child: Obx(() {
                final txt = c.previewText.value.trim();
                if (txt.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                    child: _EmptyPreview(),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                  child: _PreviewCard(controller: c),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(String title, RxBool rx, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(() => SwitchListTile.adaptive(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            title: Text(title, style: AppText.bodyBold),
            value: rx.value,
            onChanged: onChanged,
          )),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Bits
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
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class _MiniStats extends StatelessWidget {
  const _MiniStats({required this.words, required this.pages});
  final int words;
  final int pages;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.text_snippet_outlined, color: Colors.white),
          const SizedBox(height: 6),
          Text('$words words',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          Text('$pages page${pages == 1 ? '' : 's'} est.',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(height: 24, color: Color(0xFFE5E7EB));
  }
}

InputDecoration _input(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      filled: true,
      fillColor: Colors.white,
    );

class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    if (isWide) {
      return Row(
        children: children
            .map((w) => Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(bottom: 12, right: 12),
                    child: w)))
            .toList(),
      );
    }
    return Column(
        children: children
            .map((w) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: w))
            .toList());
  }
}

class _Field extends StatelessWidget {
  const _Field(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// Empty preview hint
class _EmptyPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.article_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
              child: Text(
                  'Your resume preview will appear here after you build it.',
                  style: AppText.body)),
        ],
      ),
    );
  }
}

/// Preview card with actions (copy/save/export)
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.controller});
  final ResumeController controller;

  @override
  Widget build(BuildContext context) {
    final txt = controller.previewText.value;

    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Top bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.preview_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text('Preview',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Copy',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: txt));
                      SnackbarHelper.success(
                          'Copied', 'Resume copied to clipboard.');
                    },
                    icon: const Icon(Icons.copy_all_rounded),
                  ),
                  IconButton(
                    tooltip: 'Save',
                    onPressed: () => controller.saveToHistory(),
                    icon: const Icon(Icons.bookmark_add_outlined),
                  ),
                  IconButton(
                    tooltip: 'Export PDF',
                    onPressed: () => controller
                        .openPdfInBrowser(), // snackbar per requirement
                    icon: const Icon(Icons.picture_as_pdf_rounded,
                        color: Color(0xFFE11D48)),
                  ),
                ],
              ),
            ),
            // Paper
            Container(
              width: double.infinity,
              color: const Color(0xFFFDFDFD),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: _Paper(text: txt),
            ),
          ],
        ),
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: SelectableText(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.6,
              fontSize: 14.5,
              color: Colors.black87,
            ),
      ),
    );
  }
}
