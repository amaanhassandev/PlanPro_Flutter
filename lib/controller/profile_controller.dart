// lib/controller/profile_controller.dart
import 'dart:typed_data';
import 'package:get/get.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase_repo/auth_repo.dart';
import '../helper_functions/snackbar_helper.dart';
import '../helper_functions/storage_service.dart';
import '../model/user_model.dart';
import 'notification_controller.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────
class ProfileController extends GetxController {
  final FirebaseAuthRepository _authRepo = Get.find<FirebaseAuthRepository>();

  // State
  final isLoading = false.obs;
  final isSaving = false.obs;
  final isEditing = false.obs;

  // Data
  final Rxn<UserProfile> profile = Rxn<UserProfile>();

  // Form controllers (used when editing)
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  // Derived
  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  final Rx<Uint8List?> pendingAvatar = Rx<Uint8List?>(null);
  String pendingAvatarExt = 'jpg';

  String get initials {
    final n = (profile.value?.name ?? '').trim();
    if (n.isEmpty) return 'U';
    final parts = n.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.take(1).toString().toUpperCase();
    }
    final a = parts.first.characters.take(1).toString();
    final b = parts.last.characters.take(1).toString();
    return (a + b).toUpperCase();
  }

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  // ───────────────────────────────────────────────────────────────────────
  // Load / Save (local for now, API-friendly structure)
  // ───────────────────────────────────────────────────────────────────────
  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final uid = _authRepo.currentUser?.uid;
      if (uid == null) {
        profile.value = null;
        SnackbarHelper.warning('Not signed in', 'Please login again.');
        return;
      }
      final p = await _authRepo.getUserProfile(uid);
      if (p != null) {
        profile.value = p;
      } else {
        SnackbarHelper.info('Profile', 'No profile found.');
      }
    } catch (e) {
      SnackbarHelper.error('Failed', 'Could not load profile.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProfile() async {
    if (profile.value == null) return;
    final err = _validateForm();
    if (err != null) {
      SnackbarHelper.warning('Heads up', err);
      return;
    }

    isSaving.value = true;
    try {
      final uid = _authRepo.currentUser!.uid;

      // If user picked a new avatar, upload first
      String? uploadedUrl;
      final bytes = pendingAvatar.value;
      if (bytes != null) {
        uploadedUrl = await StorageService.instance.uploadProfilePhotoBytes(
          uid: uid,
          data: bytes,
          extension: pendingAvatarExt,
        );
      }

      final updated = await _authRepo.updateUserProfile(
        uid: uid,
        name: nameCtrl.text.trim(),
        phone: phoneCtrl.text.trim(),
        emailFieldOnly: emailCtrl.text.trim(), // Firestore field only
        photoUrl: uploadedUrl, // ← adds photo if uploaded
      );

      profile.value = updated;
      pendingAvatar.value = null; // clear temp preview after success
      isEditing.value = false;
      // 🔔 Create a dynamic notification entry
      Get.find<NotificationController>().pushSystem(
        'Profile updated',
        'Your profile details were saved successfully.',
        deepLink: '/profile',
        meta: {
          'changed': {
            'name': nameCtrl.text.trim(),
            'email': emailCtrl.text.trim(),
            'phone': phoneCtrl.text.trim(),
            'avatarUpdated': uploadedUrl != null,
          }
        },
      );
      SnackbarHelper.success('Saved', 'Your profile was updated');
    } catch (e) {
      SnackbarHelper.error('Failed', 'Could not save your profile');
    } finally {
      isSaving.value = false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // Edit helpers
  // ───────────────────────────────────────────────────────────────────────
  void beginEdit() {
    final p = profile.value;
    if (p == null) return;
    nameCtrl.text = p.name;
    emailCtrl.text = p.email;
    phoneCtrl.text = p.phone ?? '';
    pendingAvatar.value = null; // ← add
    isEditing.value = true;
  }

// MODIFY cancelEdit()
  void cancelEdit() {
    isEditing.value = false;
    clearFormControllers();
    pendingAvatar.value = null; // ← add
  }

  void clearFormControllers() {
    nameCtrl.clear();
    emailCtrl.clear();
    phoneCtrl.clear();
  }

  Future<void> pickAvatar() async {
    if (!isEditing.value) return;
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // compress a bit
      );
      if (x == null) return;

      pendingAvatar.value = await x.readAsBytes();
      final name = x.name.toLowerCase();
      if (name.endsWith('.png')) {
        pendingAvatarExt = 'png';
      } else if (name.endsWith('.webp')) {
        pendingAvatarExt = 'webp';
      } else if (name.endsWith('.jpg') || name.endsWith('.jpeg')) {
        pendingAvatarExt = 'jpg';
      } else {
        pendingAvatarExt = 'jpg';
      }
    } catch (e) {
      SnackbarHelper.error('Image Picker', 'Could not select image.');
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // Validation
  // ───────────────────────────────────────────────────────────────────────
  String? _validateForm() {
    final name = nameCtrl.text.trim();
    final email = emailCtrl.text.trim();

    if (name.isEmpty) return 'Please enter your full name.';
    if (email.isEmpty || !email.contains('@')) {
      return 'Please enter a valid email address.';
    }
    // Optional: phone basic check
    final phone = phoneCtrl.text.trim();
    if (phone.isNotEmpty && phone.length < 7) {
      return 'Please enter a valid phone number.';
    }
    return null;
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();

    super.onClose();
  }
}
