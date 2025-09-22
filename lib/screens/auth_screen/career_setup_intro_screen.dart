import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/career_setup_controller.dart';
import '../../helper_functions/app_text.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/shape_backdrop.dart';

class CareerSetupIntroScreen extends StatelessWidget {
  const CareerSetupIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(CareerSetupController());
    final size = MediaQuery.of(context).size;
    final topHeight = size.height * 0.40;
    final double cardHeight =
        _clamp(size.height * 0.85, 520, size.height - 150);

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Stack(
        children: [
          // Top brand gradient with random shapes
          SizedBox(
            height: topHeight,
            width: double.infinity,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, Color(0xFF3D8BFF)],
                ),
              ),
              child: ShapeBackdrop(seed: 41),
            ),
          ),

          // Bottom fill
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: size.height - topHeight + 16,
              color: AppColors.bgLight,
            ),
          ),

          // Card
          Align(
            alignment: const Alignment(0, .08),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: SizedBox(
                height: cardHeight,
                child: Material(
                  color: AppColors.bgCard,
                  elevation: 14,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                    child: Obx(() {
                      final idx = c.currentStep.value;
                      final step = c.steps[idx];
                      final stepId = step.id;

                      final isOptional =
                          stepId == 'experience' || stepId == 'orgs';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ===== Header: Title + Pills (responsive, no overflow) =====
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isCompact = constraints.maxWidth < 700;

                              final titleArea = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Career setup', style: AppText.h2),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Step ${idx + 1} of ${c.totalSteps}: ${step.title}',
                                    style: AppText.body,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ],
                              );

                              final pills = SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(
                                    c.steps.length,
                                    (i) => Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: _Pill(
                                        label: c.steps[i].title,
                                        done: c.steps[i].completed.value,
                                        active: i == idx,
                                      ),
                                    ),
                                  ),
                                ),
                              );

                              if (isCompact) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    titleArea,
                                    const SizedBox(height: 8),
                                    SizedBox(height: 36, child: pills),
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: titleArea),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 460),
                                      child: SizedBox(height: 36, child: pills),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // Progress
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: c.progress,
                              backgroundColor: AppColors.border,
                              color: AppColors.primary,
                              minHeight: 6,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // ===== Content (scrolls) =====
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, box) {
                                final isWide = box.maxWidth >= 760;
                                return SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  child: _StepContent(
                                      controller: c, isWide: isWide),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 8),

                          // ===== Footer Buttons =====
                          Row(
                            children: [
                              if (idx > 0)
                                OutlinedButton(
                                  onPressed: c.back,
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    side: const BorderSide(
                                        color: AppColors.primary),
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 12),
                                  ),
                                  child: const Text('Back'),
                                )
                              else
                                const SizedBox.shrink(),
                              if (isOptional) ...[
                                const SizedBox(width: 12),
                                TextButton(
                                  onPressed: c.skipCurrentStep,
                                  child: const Text('Skip this step'),
                                ),
                              ],
                              const Spacer(),
                              ElevatedButton(
                                onPressed: c.next,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 22, vertical: 12),
                                  elevation: 0,
                                ),
                                child: Text(
                                  idx == c.totalSteps - 1 ? 'Finish' : 'Next',
                                  style: AppText.button,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),

          // Top overlay title
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: const [
                  Icon(Icons.work_outline, color: Colors.white),
                  SizedBox(width: 12),
                  Text("Plan Pro",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _clamp(double v, double min, double max) {
    if (v < min) return min;
    if (v > max) return max;
    return v;
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Pills
// ─────────────────────────────────────────────────────────────────────────
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.done, required this.active});
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: done
            ? const Color(0xFFE9F9EF)
            : (active ? const Color(0xFFEFF6FF) : Colors.white),
        border: Border.all(
          color: done
              ? const Color(0xFF16A34A)
              : (active ? const Color(0xFF3B82F6) : const Color(0xFFE5E7EB)),
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_checked,
            size: 16,
            color: done
                ? const Color(0xFF16A34A)
                : (active ? const Color(0xFF3B82F6) : const Color(0xFF9CA3AF)),
          ),
          const SizedBox(width: 6),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Step router
// ─────────────────────────────────────────────────────────────────────────
class _StepContent extends StatelessWidget {
  const _StepContent({required this.controller, required this.isWide});
  final CareerSetupController controller;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final idx = controller.currentStep.value;
    final id = controller.steps[idx].id;

    switch (id) {
      case 'personal':
        return _PersonalStep(c: controller, isWide: isWide);
      case 'education':
        return _EducationStep(c: controller);
      case 'experience':
        return _ExperienceStep(c: controller);
      case 'orgs':
        return _OrganizationsStep(c: controller);
      case 'interests':
        return _InterestsStep(c: controller);
      case 'skills':
        return _SkillsStep(c: controller);
      case 'languages':
        return _LanguagesStep(c: controller);
      case 'review':
      default:
        return _ReviewStep(c: controller);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────
InputDecoration _input(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );

Future<void> _pickDate(BuildContext context, TextEditingController ctrl) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(1950),
    lastDate: DateTime(now.year + 6),
  );
  if (picked != null) {
    ctrl.text = '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
  }
}

String _two(int v) => v < 10 ? '0$v' : '$v';

// Wrap so fields behave in Row/Column without hard widths.
class _Field extends StatelessWidget {
  const _Field(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final parentRow = context.findAncestorWidgetOfExactType<Row>();
    if (parentRow != null) return Expanded(child: _pad(child));
    return _pad(child);
  }

  Widget _pad(Widget c) =>
      Padding(padding: const EdgeInsets.only(bottom: 12, right: 12), child: c);
}

List<Widget> _withGaps(List<Widget> kids) => kids;

// ─────────────────────────────────────────────────────────────────────────
// PERSONAL
// ─────────────────────────────────────────────────────────────────────────
class _PersonalStep extends StatelessWidget {
  const _PersonalStep({required this.c, required this.isWide});
  final CareerSetupController c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final row1 = [
      _Field(TextField(
        controller: c.fullNameCtrl,
        textCapitalization: TextCapitalization.words,
        decoration: _input('Full name', Icons.person_outline),
      )),
      _Field(TextField(
        controller: c.emailCtrl,
        keyboardType: TextInputType.emailAddress,
        decoration: _input('Email', Icons.email_outlined),
      )),
      _Field(TextField(
        controller: c.phoneCtrl,
        keyboardType: TextInputType.phone,
        decoration: _input('Mobile number', Icons.call_outlined),
      )),
    ];

    final row2 = [
      _Field(Obx(() => DropdownButtonFormField<String>(
            value: c.gender.value,
            items: c.genders
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => c.gender.value = v,
            decoration: _input('Gender', Icons.wc_outlined),
          ))),
      _Field(Obx(() => DropdownButtonFormField<String>(
            value: c.country.value,
            items: c.countries
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => c.country.value = v,
            decoration: _input('Country', Icons.public_outlined),
          ))),
      _Field(TextField(
        controller: c.cityCtrl,
        textCapitalization: TextCapitalization.words,
        decoration: _input('City', Icons.location_city_outlined),
      )),
    ];

    final row3 = [
      _Field(TextField(
        controller: c.linkedinCtrl,
        decoration: _input('LinkedIn URL (optional)', Icons.link_outlined),
      )),
      _Field(TextField(
        controller: c.addressCtrl,
        decoration: _input('Address (optional)', Icons.home_outlined),
      )),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Your details', style: AppText.h2),
      const SizedBox(height: 12),
      isWide
          ? Row(children: _withGaps(row1))
          : Column(children: _withGaps(row1)),
      isWide
          ? Row(children: _withGaps(row2))
          : Column(children: _withGaps(row2)),
      isWide
          ? Row(children: _withGaps(row3))
          : Column(children: _withGaps(row3)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// EDUCATION (multi)
// ─────────────────────────────────────────────────────────────────────────
class _EducationStep extends StatelessWidget {
  const _EducationStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Education', style: AppText.h2),
      const SizedBox(height: 8),
      Obx(() => Column(
            children: [
              for (int i = 0; i < c.educations.length; i++)
                _EducationCard(c: c, index: i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => c.addEducation(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add education'),
                ),
              ),
            ],
          )),
    ]);
  }
}

class _EducationCard extends StatelessWidget {
  const _EducationCard({required this.c, required this.index});
  final CareerSetupController c;
  final int index;

  @override
  Widget build(BuildContext context) {
    final e = c.educations[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16), // add padding for better spacing
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ───────────── Degree + Major + Remove ─────────────
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Obx(() => DropdownButtonFormField<String>(
                        value: e.degree.value,
                        isExpanded: true, // ✅ avoids overflow
                        items: c.degrees
                            .map((d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(
                                    d,
                                    overflow: TextOverflow
                                        .ellipsis, // ✅ truncate long text
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          e.degree.value = v;
                          e.fieldOfStudy.value = null; // reset on change
                        },
                        decoration: _input('Degree', Icons.school_outlined),
                      )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Obx(() {
                    final degree = e.degree.value;
                    final majors = c.majorsFor(degree);
                    final enabled = (degree != null);

                    return DropdownButtonFormField<String>(
                      value: e.fieldOfStudy.value,
                      isExpanded: true, // ✅ use full width
                      items: majors
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                m,
                                overflow:
                                    TextOverflow.ellipsis, // ✅ trim long majors
                              ),
                            ),
                          )
                          .toList(),
                      onChanged:
                          enabled ? (v) => e.fieldOfStudy.value = v : null,
                      decoration: _input(
                        enabled ? 'Field of study' : 'Field of study (n/a)',
                        Icons.menu_book_outlined,
                      ),
                    );
                  }),
                ),
                if (c.educations.length > 1) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Remove',
                    onPressed: () => c.removeEducation(index),
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // ───────────── Institute ─────────────
            TextField(
              controller: e.institute,
              decoration: _input('Institute', Icons.apartment_outlined),
            ),
            const SizedBox(height: 16),

            // ───────────── City + Country ─────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: e.city,
                    decoration: _input('City', Icons.location_city_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                        value: e.country.value,
                        isExpanded: true, // ✅ prevents text overflow
                        items: c.countries
                            .map((ct) => DropdownMenuItem(
                                  value: ct,
                                  child: Text(
                                    ct,
                                    overflow: TextOverflow
                                        .ellipsis, // ✅ trims long names
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => e.country.value = v,
                        decoration: _input('Country', Icons.public_outlined),
                      )),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ───────────── Graduation year ─────────────
            TextField(
              controller: e.graduationYear,
              keyboardType: TextInputType.number,
              decoration: _input('Graduation year', Icons.date_range_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// EXPERIENCE (multi, optional)
// ─────────────────────────────────────────────────────────────────────────
class _ExperienceStep extends StatelessWidget {
  const _ExperienceStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        children: [
          Text('Work experience', style: AppText.h2),
          const SizedBox(width: 8),
          const Text('(optional)', style: TextStyle(color: Colors.grey)),
        ],
      ),
      const SizedBox(height: 8),
      Obx(() => Column(
            children: [
              for (int i = 0; i < c.experiences.length; i++)
                _ExperienceCard(c: c, index: i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => c.addExperience(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add experience'),
                ),
              ),
            ],
          )),
    ]);
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({required this.c, required this.index});
  final CareerSetupController c;
  final int index;

  @override
  Widget build(BuildContext context) {
    final x = c.experiences[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ───────────── Row 1: Designation (full width) ─────────────
            TextField(
              controller: x.designation,
              decoration: _input('Designation', Icons.badge_outlined),
            ),
            const SizedBox(height: 12),

            // ───────────── Row 2: Employer + Remove ─────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: x.employer,
                    decoration: _input('Employer', Icons.apartment_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => c.removeExperience(index),
                  icon:
                      const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 3: City + Country ─────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: x.city,
                    decoration: _input('City', Icons.location_city_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                        value: x.country.value,
                        isExpanded: true, // ✅ prevents label/value overlap
                        items: c.countries
                            .map(
                              (ct) => DropdownMenuItem(
                                value: ct,
                                child: Text(
                                  ct,
                                  overflow: TextOverflow
                                      .ellipsis, // ✅ trims long names
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => x.country.value = v,
                        decoration: _input('Country', Icons.public_outlined),
                      )),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 4: From, To, Current ─────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: x.fromDate,
                    readOnly: true,
                    onTap: () => _pickDate(context, x.fromDate),
                    decoration:
                        _input('From date', Icons.calendar_today_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => TextField(
                        controller: x.toDate,
                        readOnly: true,
                        onTap: x.isCurrent.value
                            ? null
                            : () => _pickDate(context, x.toDate),
                        decoration: _input(
                          x.isCurrent.value ? 'To date (current)' : 'To date',
                          Icons.calendar_month_outlined,
                        ),
                      )),
                ),
                const SizedBox(width: 12),
                Obx(() => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: x.isCurrent.value,
                          onChanged: (v) => c.toggleExperienceCurrent(index, v),
                        ),
                        const SizedBox(width: 6),
                        const Text('Current'),
                      ],
                    )),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 5: Responsibilities ─────────────
            TextField(
              controller: x.responsibilities,
              maxLines: 3,
              decoration: _input(
                'Responsibilities / achievements',
                Icons.list_alt_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// ORGANIZATIONS / VOLUNTEERING (multi, optional)
// ─────────────────────────────────────────────────────────────────────────
class _OrganizationsStep extends StatelessWidget {
  const _OrganizationsStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        children: [
          Text('Volunteering', style: AppText.h2),
          const SizedBox(width: 8),
          const Text('(optional)', style: TextStyle(color: Colors.grey)),
        ],
      ),
      const SizedBox(height: 8),
      Obx(() => Column(
            children: [
              for (int i = 0; i < c.orgs.length; i++)
                _OrganizationCard(c: c, index: i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => c.addOrganization(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add organization'),
                ),
              ),
            ],
          )),
    ]);
  }
}

class _OrganizationCard extends StatelessWidget {
  const _OrganizationCard({required this.c, required this.index});
  final CareerSetupController c;
  final int index;

  @override
  Widget build(BuildContext context) {
    final o = c.orgs[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ───────────── Row 1: Organization (full width) ─────────────
            TextField(
              controller: o.name,
              decoration: _input('Organization', Icons.groups_outlined),
            ),
            const SizedBox(height: 12),

            // ───────────── Row 2: Role + Remove ─────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: o.role,
                    decoration: _input('Role', Icons.badge_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => c.removeOrganization(index),
                  icon:
                      const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 3: City + Country ─────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: o.city,
                    decoration: _input('City', Icons.location_city_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                        value: o.country.value,
                        isExpanded: true,
                        items: c.countries
                            .map(
                              (ct) => DropdownMenuItem(
                                value: ct,
                                child: Text(
                                  ct,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => o.country.value = v,
                        decoration: _input('Country', Icons.public_outlined),
                      )),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 4: From, To, Current ─────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: o.fromDate,
                    readOnly: true,
                    onTap: () => _pickDate(context, o.fromDate),
                    decoration:
                        _input('From date', Icons.calendar_today_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => TextField(
                        controller: o.toDate,
                        readOnly: true,
                        onTap: o.isCurrent.value
                            ? null
                            : () => _pickDate(context, o.toDate),
                        decoration: _input(
                          o.isCurrent.value ? 'To date (current)' : 'To date',
                          Icons.calendar_month_outlined,
                        ),
                      )),
                ),
                const SizedBox(width: 12),
                Obx(() => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: o.isCurrent.value,
                          onChanged: (v) =>
                              c.toggleOrganizationCurrent(index, v),
                        ),
                        const SizedBox(width: 6),
                        const Text('Current'),
                      ],
                    )),
              ],
            ),
            const SizedBox(height: 12),

            // ───────────── Row 5: Description ─────────────
            TextField(
              controller: o.description,
              maxLines: 3,
              decoration: _input(
                'Description / impact (optional)',
                Icons.list_alt_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// INTERESTS
// ─────────────────────────────────────────────────────────────────────────
class _InterestsStep extends StatelessWidget {
  const _InterestsStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('What are you interested in?', style: AppText.h2),
      const SizedBox(height: 12),
      Obx(() => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.interestOptions.map((opt) {
              final selected = c.selectedInterests.contains(opt);
              return ChoiceChip(
                label: Text(opt),
                selected: selected,
                onSelected: (_) => c.toggleInterest(opt),
                selectedColor: const Color(0xFFEFF6FF),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF1F6FEB) : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: Colors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF3B82F6)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
              );
            }).toList(),
          )),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// SKILLS (technical + soft)
// ─────────────────────────────────────────────────────────────────────────
class _SkillsStep extends StatelessWidget {
  const _SkillsStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Technical skills', style: AppText.h2),
      const SizedBox(height: 12),
      Obx(() => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.technicalSkills.map((opt) {
              final selected = c.selectedTechnicalSkills.contains(opt);
              return FilterChip(
                label: Text(opt),
                selected: selected,
                onSelected: (_) => c.toggleTechnicalSkill(opt),
                selectedColor: const Color(0xFFE9F9EF),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF16A34A) : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: Colors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
              );
            }).toList(),
          )),
      const SizedBox(height: 18),
      Text('Soft skills', style: AppText.h2),
      const SizedBox(height: 12),
      Obx(() => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: c.softSkills.map((opt) {
              final selected = c.selectedSoftSkills.contains(opt);
              return FilterChip(
                label: Text(opt),
                selected: selected,
                onSelected: (_) => c.toggleSoftSkill(opt),
                selectedColor: const Color(0xFFE9F9EF),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF16A34A) : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: Colors.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
              );
            }).toList(),
          )),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// LANGUAGES (multi)
// ─────────────────────────────────────────────────────────────────────────
class _LanguagesStep extends StatelessWidget {
  const _LanguagesStep({required this.c});
  final CareerSetupController c;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Languages', style: AppText.h2),
      const SizedBox(height: 8),
      Obx(() => Column(
            children: [
              for (int i = 0; i < c.languages.length; i++)
                _LanguageRow(c: c, index: i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => c.addLanguage(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add language'),
                ),
              ),
            ],
          )),
    ]);
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.c, required this.index});
  final CareerSetupController c;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = c.languages[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // ───────────── Language ─────────────
          Expanded(
            child: Obx(() => DropdownButtonFormField<String>(
                  value: l.language.value,
                  isExpanded: true, // ✅ prevents overlap
                  items: c.languageOptions
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              overflow:
                                  TextOverflow.ellipsis, // ✅ trim long names
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => l.language.value = v,
                  decoration: _input('Language', Icons.language_outlined),
                )),
          ),
          const SizedBox(width: 12),

          // ───────────── Proficiency ─────────────
          Expanded(
            child: Obx(() => DropdownButtonFormField<String>(
                  value: l.proficiency.value,
                  isExpanded: true, // ✅ prevents overlap
                  items: c.proficiencyOptions
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              overflow:
                                  TextOverflow.ellipsis, // ✅ trim long names
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => l.proficiency.value = v,
                  decoration: _input('Proficiency', Icons.assessment_outlined),
                )),
          ),
          const SizedBox(width: 8),

          // ───────────── Remove Button ─────────────
          if (c.languages.length > 1)
            IconButton(
              tooltip: 'Remove',
              onPressed: () => c.removeLanguage(index),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// REVIEW
// ─────────────────────────────────────────────────────────────────────────
class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.c});
  final CareerSetupController c;

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 170,
                child: Text(label,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
            Expanded(
                child: Text(value.isEmpty ? '-' : value, style: AppText.body)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Review & confirm', style: AppText.h2),
      const SizedBox(height: 12),

      // Personal
      _row('Full name', c.fullNameCtrl.text.trim()),
      _row('Email', c.emailCtrl.text.trim()),
      _row('Mobile', c.phoneCtrl.text.trim()),
      _row('Gender', c.gender.value ?? ''),
      _row('Country', c.country.value ?? ''),
      _row('City', c.cityCtrl.text.trim()),
      _row('LinkedIn', c.linkedinCtrl.text.trim()),
      _row('Address', c.addressCtrl.text.trim()),
      const SizedBox(height: 8),

      // Education
      const Text('Education', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      if (c.educations.isEmpty) const Text('-', style: AppText.body),
      for (final e in c.educations)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('Degree', e.degree.value ?? ''),
              _row('Field of study', e.fieldOfStudy.value ?? ''),
              _row('Institute', e.institute.text.trim()),
              _row('City', e.city.text.trim()),
              _row('Country', e.country.value ?? ''),
              _row('Grad year', e.graduationYear.text.trim()),
            ],
          ),
        ),

      // Experience
      const SizedBox(height: 6),
      const Text('Experience (optional)',
          style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      if (c.experiences.isEmpty) const Text('-', style: AppText.body),
      for (final x in c.experiences)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('Designation', x.designation.text.trim()),
              _row('Employer', x.employer.text.trim()),
              _row('City', x.city.text.trim()),
              _row('Country', x.country.value ?? ''),
              _row('From', x.fromDate.text.trim()),
              _row('To/Current',
                  x.isCurrent.value ? 'Current' : x.toDate.text.trim()),
              _row('Responsibilities', x.responsibilities.text.trim()),
            ],
          ),
        ),

      // Organizations
      const SizedBox(height: 6),
      const Text('Organizations / Volunteering (optional)',
          style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      if (c.orgs.isEmpty) const Text('-', style: AppText.body),
      for (final o in c.orgs)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('Organization', o.name.text.trim()),
              _row('Role', o.role.text.trim()),
              _row('City', o.city.text.trim()),
              _row('Country', o.country.value ?? ''),
              _row('From', o.fromDate.text.trim()),
              _row('To/Current',
                  o.isCurrent.value ? 'Current' : o.toDate.text.trim()),
              _row('Description', o.description.text.trim()),
            ],
          ),
        ),

      const SizedBox(height: 6),
      _row('Interests', c.selectedInterests.join(', ')),
      _row('Tech skills', c.selectedTechnicalSkills.join(', ')),
      _row('Soft skills', c.selectedSoftSkills.join(', ')),

      const SizedBox(height: 6),
      const Text('Languages', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      if (c.languages.isEmpty) const Text('-', style: AppText.body),
      for (final l in c.languages)
        _row('•', '${l.language.value ?? ''} — ${l.proficiency.value ?? ''}'),
    ]);
  }
}
