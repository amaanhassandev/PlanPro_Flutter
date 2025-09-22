import 'package:cloud_firestore/cloud_firestore.dart';

/// Keep the name `UserProfile` since you’re already using it.
/// Includes: uid, name, email, photo, phone, onboarding flag and timestamps.
class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final String? phone;
  final bool onboardingComplete;
  final DateTime createdAt;
  final DateTime? lastLogin;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    this.phone,
    this.onboardingComplete = false,
    required this.createdAt,
    this.lastLogin,
  });

  /// Factory to create a profile from a FirebaseAuth.User (minimal)
  factory UserProfile.fromAuthUser({
    required String uid,
    required String? email,
    required String? displayName,
    String? photoUrl,
    String? phone,
  }) {
    return UserProfile(
      uid: uid,
      email: email ?? '',
      name: displayName?.trim().isNotEmpty == true ? displayName!.trim() : '',
      photoUrl: photoUrl,
      phone: phone,
      onboardingComplete: false,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );
  }

  /// Serialize to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'phone': phone,
      'onboardingComplete': onboardingComplete,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLogin': lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
    };
  }

  /// Deserialize from Firestore map
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      email: (map['email'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      photoUrl: map['photoUrl'] as String?,
      phone: map['phone'] as String?,
      onboardingComplete: (map['onboardingComplete'] ?? false) as bool,
      createdAt: _toDate(map['createdAt']),
      lastLogin: _toNullableDate(map['lastLogin']),
    );
  }

  /// Create from a Firestore doc
  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserProfile.fromMap(data);
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? photoUrl,
    String? phone,
    bool? onboardingComplete,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return UserProfile(
      uid: uid,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      phone: phone ?? this.phone,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  static DateTime _toDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return DateTime.now();
    // (fallback to now to avoid crashes if field is missing)
  }

  static DateTime? _toNullableDate(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
  }
}
