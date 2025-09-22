import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/cover_letter_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';
import '../../helper_functions/snackbar_helper.dart';

class CoverLetterGeneratorScreen extends StatefulWidget {
  const CoverLetterGeneratorScreen({super.key});

  @override
  State<CoverLetterGeneratorScreen> createState() =>
      _CoverLetterGeneratorScreenState();
}

class _CoverLetterGeneratorScreenState
    extends State<CoverLetterGeneratorScreen> {
  final CoverLetterController c = Get.put(CoverLetterController());

  // Form controllers
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final dateCtrl = TextEditingController();
  final managerCtrl = TextEditingController();

  final jobTitleCtrl = TextEditingController();
  final companyCtrl = TextEditingController();
  final skillsCtrl = TextEditingController();
  final expCtrl = TextEditingController();
  final jdCtrl = TextEditingController();

  final achievementCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Seed from restored draft
    nameCtrl.text = c.applicantName.value;
    emailCtrl.text = c.applicantEmail.value;
    phoneCtrl.text = c.applicantPhone.value;
    locationCtrl.text = c.applicantLocation.value;
    dateCtrl.text = c.todayDate.value;
    managerCtrl.text = c.hiringManager.value;

    jobTitleCtrl.text = c.jobTitle.value;
    companyCtrl.text = c.companyName.value;
    skillsCtrl.text = c.skillsCSV.value;
    expCtrl.text = c.experienceSummary.value;
    jdCtrl.text = c.jobDescriptionSnippet.value;

    // Listeners → controller (draft auto-saves)
    nameCtrl.addListener(() => c.setApplicant(name: nameCtrl.text));
    emailCtrl.addListener(() => c.setApplicant(email: emailCtrl.text));
    phoneCtrl.addListener(() => c.setApplicant(phone: phoneCtrl.text));
    locationCtrl.addListener(() => c.setApplicant(location: locationCtrl.text));
    dateCtrl.addListener(() => c.setMeta(date: dateCtrl.text));
    managerCtrl.addListener(() => c.setMeta(manager: managerCtrl.text));

    jobTitleCtrl.addListener(() => c.setJob(title: jobTitleCtrl.text));
    companyCtrl.addListener(() => c.setJob(company: companyCtrl.text));
    skillsCtrl.addListener(() => c.setJob(skillsCsv: skillsCtrl.text));
    expCtrl.addListener(() => c.setJob(experience: expCtrl.text));
    jdCtrl.addListener(() => c.setJob(jdSnippet: jdCtrl.text));
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    locationCtrl.dispose();
    dateCtrl.dispose();
    managerCtrl.dispose();
    jobTitleCtrl.dispose();
    companyCtrl.dispose();
    skillsCtrl.dispose();
    expCtrl.dispose();
    jdCtrl.dispose();
    achievementCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = 240.0;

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
                height: height,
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
                        color: Color(0x1F000000),
                        blurRadius: 16,
                        offset: Offset(0, 6))
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ShapeBackdrop(seed: 141),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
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
                                      const Text('Cover letter',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800)),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'History',
                                        onPressed: _openHistorySheet,
                                        icon: const Icon(Icons.history_rounded,
                                            color: Colors.white),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "Craft a tailored, professional letter in minutes.",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 5,
                                    children: const [
                                      _HeaderChip('ATS-friendly'),
                                      _HeaderChip('Custom tone'),
                                      _HeaderChip('Multiple templates'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Obx(() => _MiniStats(
                                  words: c.wordCount,
                                  chars: c.charCount,
                                )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Form card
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
                          _SectionTitle('Applicant details'),
                          const SizedBox(height: 10),
                          _ResponsiveRow(children: [
                            _Field(TextField(
                              controller: nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration:
                                  _input('Full name', Icons.person_outline),
                            )),
                            _Field(TextField(
                              controller: emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration:
                                  _input('Email', Icons.alternate_email),
                            )),
                          ]),
                          _ResponsiveRow(children: [
                            _Field(TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: _input('Phone', Icons.call_outlined),
                            )),
                            _Field(TextField(
                              controller: locationCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: _input(
                                  'Location (optional)', Icons.place_outlined),
                            )),
                          ]),
                          _ResponsiveRow(children: [
                            _Field(TextField(
                              controller: managerCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: _input('Hiring manager (optional)',
                                  Icons.badge_outlined),
                            )),
                            _Field(
                              TextField(
                                controller: dateCtrl,
                                readOnly: true, // prevent keyboard
                                decoration: _input(
                                  'Date (YYYY-MM-DD, optional)',
                                  Icons.event_note_outlined,
                                ),
                                onTap: () async {
                                  FocusScope.of(context).requestFocus(
                                      FocusNode()); // hide keyboard
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    dateCtrl.text = picked
                                        .toIso8601String()
                                        .split('T')
                                        .first;
                                    // Example format: 2025-08-25
                                  }
                                },
                              ),
                            )
                          ]),
                          const SizedBox(height: 16),
                          _Divider(),
                          _SectionTitle('Job & skills'),
                          const SizedBox(height: 10),
                          _ResponsiveRow(children: [
                            _Field(TextField(
                              controller: jobTitleCtrl,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: _input(
                                  'Job title (e.g., Flutter Developer)',
                                  Icons.work_outline),
                            )),
                            _Field(TextField(
                              controller: companyCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration:
                                  _input('Company', Icons.apartment_outlined),
                            )),
                          ]),
                          _Field(TextField(
                            controller: skillsCtrl,
                            decoration: _input(
                                'Skills (comma-separated: Dart, REST, Git)',
                                Icons.tips_and_updates_outlined),
                          )),
                          _Field(TextField(
                            controller: expCtrl,
                            maxLines: 3,
                            decoration: _input('Experience summary (2–3 lines)',
                                Icons.description_outlined),
                          )),
                          _Field(TextField(
                            controller: jdCtrl,
                            maxLines: 2,
                            decoration: _input('JD keywords (optional)',
                                Icons.fact_check_outlined),
                          )),
                          const SizedBox(height: 16),
                          _Divider(),
                          _SectionTitle('Achievements (optional)'),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: achievementCtrl,
                                  decoration: _input(
                                      'Add a measurable result (e.g., “Reduced churn by 12%”)',
                                      Icons.add_task_outlined),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () {
                                  final t = achievementCtrl.text.trim();
                                  if (t.isEmpty) return;
                                  c.addAchievement(t);
                                  achievementCtrl.clear();
                                },
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            if (c.achievements.isEmpty) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                    'Tip: 1–3 bullets help quantify impact.',
                                    style: AppText.muted),
                              );
                            }
                            return Wrap(
                              spacing: 8,
                              runSpacing: -6,
                              children:
                                  List.generate(c.achievements.length, (i) {
                                final line = c.achievements[i];
                                return Chip(
                                  label: Text(line),
                                  onDeleted: () => c.removeAchievementAt(i),
                                  deleteIcon:
                                      const Icon(Icons.close_rounded, size: 16),
                                  backgroundColor: const Color(0xFFEFF6FF),
                                  shape: const StadiumBorder(
                                      side:
                                          BorderSide(color: Color(0xFF3B82F6))),
                                );
                              }),
                            );
                          }),
                          const SizedBox(height: 16),
                          _Divider(),
                          _SectionTitle('Style & template'),
                          const SizedBox(height: 10),
                          _StyleRow(controller: c),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Generate bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => c.resetAll(),
                        icon: const Icon(Icons.restore_outlined),
                        label: const Text('Reset'),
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
                                : () => c.generate(),
                            icon: c.isGenerating.value
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(
                                    Icons.auto_fix_high_rounded,
                                    color: Colors.white,
                                  ),
                            label: Text(c.isGenerating.value
                                ? 'Generating...'
                                : 'Generate'),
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
                final txt = c.generatedLetter.value;
                if (txt.trim().isEmpty) {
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

  void _openHistorySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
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
                          borderRadius: BorderRadius.circular(999))),
                  const SizedBox(height: 12),
                  const Text('Saved letters',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child:
                          Text('No saved letters yet.', style: AppText.muted),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final d = items[i];
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 0),
                            leading: const Icon(Icons.description_outlined,
                                color: AppColors.primary),
                            title: Text(d.title,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                                '${d.createdAt.toLocal()}'.split('.').first,
                                style: AppText.muted),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => c.deleteFromHistory(d.id),
                            ),
                            onTap: () {
                              // Load into preview area
                              c.generatedLetter.value = d.body;
                              Navigator.pop(context);
                              SnackbarHelper.info(
                                  'Loaded', 'Letter opened in preview.');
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
/// Small bits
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
  const _MiniStats({required this.words, required this.chars});
  final int words;
  final int chars;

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
          Text('$chars chars',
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
              .toList());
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

/// Style controls row
class _StyleRow extends StatelessWidget {
  const _StyleRow({required this.controller});
  final CoverLetterController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tone chips
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Tone', style: AppText.bodyBold),
        ),
        const SizedBox(height: 6),
        Obx(() => Wrap(
              spacing: 8,
              runSpacing: -6,
              children: LetterTone.values.map((t) {
                final selected = controller.selectedTone.value == t;
                return ChoiceChip(
                  label: Text(toneLabel(t)),
                  selected: selected,
                  onSelected: (_) => controller.setTone(t),
                  selectedColor: const Color(0xFFEFF6FF),
                  labelStyle: TextStyle(
                    color: selected ? const Color(0xFF1F6FEB) : Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: Colors.white,
                  shape: StadiumBorder(
                    side: BorderSide(
                        color: selected
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFFE5E7EB)),
                  ),
                );
              }).toList(),
            )),
        const SizedBox(height: 12),

        // Length
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Length', style: AppText.bodyBold),
        ),
        const SizedBox(height: 6),
        Obx(() => Row(
              children: LetterLength.values.map((l) {
                final selected = controller.selectedLength.value == l;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: InkWell(
                      onTap: () => controller.setLength(l),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              selected ? const Color(0xFFE9F9EF) : Colors.white,
                          border: Border.all(
                              color: selected
                                  ? const Color(0xFF16A34A)
                                  : AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(lengthLabel(l),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? const Color(0xFF16A34A)
                                  : Colors.black87,
                            )),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
        const SizedBox(height: 12),

        // Language + Template
        _ResponsiveRow(children: [
          _Field(Obx(() => DropdownButtonFormField<LetterLanguage>(
                value: controller.selectedLanguage.value,
                items: LetterLanguage.values
                    .map((e) => DropdownMenuItem(
                        value: e, child: Text(languageLabel(e))))
                    .toList(),
                decoration: _input('Language', Icons.translate_rounded),
                onChanged: (v) => v != null ? controller.setLanguage(v) : null,
              ))),
          _Field(Obx(() {
            final idx = controller.selectedTemplateIndex.value;
            return InputDecorator(
              decoration: _input('Template', Icons.view_compact_alt_rounded),
              child: Row(
                children: List.generate(3, (i) {
                  final active = idx == i;
                  return Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                    child: ChoiceChip(
                      label: Text('T${i + 1}'),
                      selected: active,
                      onSelected: (_) => controller.setTemplateIndex(i),
                      selectedColor: const Color(0xFFEFF6FF),
                      labelStyle: TextStyle(
                        color:
                            active ? const Color(0xFF1F6FEB) : Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: StadiumBorder(
                        side: BorderSide(
                            color: active
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFFE5E7EB)),
                      ),
                      backgroundColor: Colors.white,
                    ),
                  );
                }),
              ),
            );
          })),
        ]),
      ],
    );
  }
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
              'Your letter preview will appear here after generation.',
              style: AppText.body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Preview card with actions
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.controller});
  final CoverLetterController controller;

  @override
  Widget build(BuildContext context) {
    final txt = controller.generatedLetter.value;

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
                    onPressed: () => controller.copyToClipboard(),
                    icon: const Icon(Icons.copy_all_rounded),
                  ),
                  IconButton(
                    tooltip: 'Save',
                    onPressed: () => controller.saveToHistory(),
                    icon: const Icon(Icons.bookmark_add_outlined),
                  ),
                  IconButton(
                    tooltip: 'Export PDF',
                    onPressed: () => controller.openPdfInBrowser(),
                    icon: const Icon(Icons.picture_as_pdf_rounded,
                        color: Color(0xFFE11D48)),
                  ),
                ],
              ),
            ),
            // Document surface
            Container(
              width: double.infinity,
              color: const Color(0xFFFDFDFD),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: _LetterPaper(text: txt),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paper-like area for letter text
class _LetterPaper extends StatelessWidget {
  const _LetterPaper({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final themeTitle = Theme.of(context).textTheme;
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
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: SelectableText(
        text,
        style: themeTitle.bodyMedium?.copyWith(
          height: 1.6,
          fontSize: 14.5,
          color: Colors.black87,
        ),
      ),
    );
  }
}
