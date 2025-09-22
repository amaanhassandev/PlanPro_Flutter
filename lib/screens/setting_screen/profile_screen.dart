// lib/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/profile_controller.dart';
import '../../helper_functions/app_theme.dart'; // AppColors
import '../../helper_functions/app_text.dart'; // AppText
import '../../helper_functions/shape_backdrop.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController c = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    const headerH = 180.0;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('My Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [
          Obx(() {
            final editing = c.isEditing.value;
            if (editing) {
              return Row(children: [
                IconButton(
                  tooltip: 'Cancel',
                  onPressed: c.cancelEdit,
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Save',
                  onPressed: c.isSaving.value ? null : c.saveProfile,
                  icon: c.isSaving.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.check_rounded, color: Colors.white),
                ),
              ]);
            }
            return IconButton(
              tooltip: 'Edit',
              onPressed: c.beginEdit,
              icon: const Icon(Icons.edit_rounded, color: Colors.white),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        final p = c.profile.value;
        if (p == null) {
          return Center(
            child: Text('No profile found', style: AppText.body),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => c.fetchProfile(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header band
              SliverToBoxAdapter(
                child: Container(
                  height: headerH,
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
                          offset: Offset(0, 6)),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ShapeBackdrop(seed: 84),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Avatar & name
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _Avatar(controller: c, radius: 36),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(c.greeting,
                                              style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12)),
                                          Text(
                                              p.name.isEmpty
                                                  ? '[Your Name]'
                                                  : p.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 20)),
                                          if (p.email.isNotEmpty)
                                            Text(p.email,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Details card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                            _SectionTitle('Contact & About'),
                            const SizedBox(height: 10),
                            _ResponsiveRow(children: [
                              _Field(_editable(
                                label: 'Full name',
                                icon: Icons.person_outline_rounded,
                                controller: c.nameCtrl,
                                value: p.name,
                                editable: c.isEditing.value,
                              )),
                              _Field(_editable(
                                label: 'Email',
                                icon: Icons.email_outlined,
                                controller: c.emailCtrl,
                                value: p.email,
                                editable: c.isEditing.value,
                                keyboard: TextInputType.emailAddress,
                              )),
                            ]),
                            _ResponsiveRow(children: [
                              _Field(_editable(
                                label: 'Phone',
                                icon: Icons.call_outlined,
                                controller: c.phoneCtrl,
                                value: p.phone ?? 'NA',
                                editable: c.isEditing.value,
                                keyboard: TextInputType.phone,
                              )),
                            ]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Small helpers
  // ─────────────────────────────────────────────────────────────────────────
  static Widget _editable({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required String value,
    required bool editable,
    int maxLines = 1,
    TextInputType? keyboard,
  }) {
    if (editable) {
      return TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        decoration: _input(label, icon),
      );
    }
    // read-only display
    final shown = (value.trim().isEmpty) ? '—' : value.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              shown,
              style: AppText.body,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  static InputDecoration _input(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Bits
/// ─────────────────────────────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  const _Avatar({required this.controller, required this.radius});
  final ProfileController controller;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.profile.value!;
      final bytes = controller.pendingAvatar.value;
      final url = (p.photoUrl ?? '').trim();
      final hasPending = bytes != null;
      final hasUrl = url.isNotEmpty;

      return GestureDetector(
        onTap: controller.isEditing.value ? controller.pickAvatar : null,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: const Color(0x22FFFFFF),
          child: CircleAvatar(
            radius: radius - 3,
            backgroundColor:
                (hasPending || hasUrl) ? Colors.transparent : Colors.white,
            backgroundImage: hasPending
                ? MemoryImage(bytes)
                : (hasUrl ? NetworkImage(url) as ImageProvider : null),
            child: (hasPending || hasUrl)
                ? null
                : Text(
                    controller.initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
          ),
        ),
      );
    });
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
                    child: w,
                  ),
                ))
            .toList(),
      );
    }
    return Column(
      children: children
          .map((w) =>
              Padding(padding: const EdgeInsets.only(bottom: 12), child: w))
          .toList(),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}
