// lib/data/firebase_auth_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../model/user_model.dart';

class FirebaseAuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Read the profile doc (or null if not found)
  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(doc.data()!);
  }

  Future<UserProfile> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? photoUrl,
    String? emailFieldOnly,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name.trim();
    if (phone != null) data['phone'] = phone.trim();
    if (photoUrl != null) data['photoUrl'] = photoUrl.trim();
    if (emailFieldOnly != null) data['email'] = emailFieldOnly.trim();

    if (data.isNotEmpty) {
      await _usersRef.doc(uid).set(data, SetOptions(merge: true));
    }

    // Reflect in FirebaseAuth profile where applicable
    final u = _auth.currentUser;
    if (u != null) {
      if (name != null && name.trim().isNotEmpty) {
        await u.updateDisplayName(name.trim());
      }
      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        await u.updatePhotoURL(photoUrl.trim());
      }
    }

    final snap = await _usersRef.doc(uid).get();
    return UserProfile.fromMap(snap.data()!);
  }

  /// Upsert raw fields into users/{uid} with merge
  Future<void> upsertProfileFields(
      String uid, Map<String, dynamic> data) async {
    await _usersRef.doc(uid).set(data, SetOptions(merge: true));
  }

  /// Mark onboardingComplete (default: true)
  Future<void> completeOnboarding(String uid, {bool value = true}) async {
    await _usersRef.doc(uid).update({'onboardingComplete': value});
  }

  /// Send a password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Send email verification to the currently signed-in user
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-user', message: 'Not signed in.');
    }
    await user.sendEmailVerification();
  }

  /// ---------------------------
  /// EMAIL/PASSWORD AUTH
  /// ---------------------------

  /// Sign up then create/merge a profile document
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    String? phone,
    bool sendVerification = true,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'User creation failed',
      );
    }

    // Update FirebaseAuth displayName (nice to have)
    if (name.trim().isNotEmpty) {
      await user.updateDisplayName(name.trim());
    }

    // Upsert profile doc (server timestamps)
    await _usersRef.doc(user.uid).set({
      'uid': user.uid,
      'email': email,
      'name': name.trim(),
      'photoUrl': user.photoURL,
      'phone': phone ?? user.phoneNumber,
      'onboardingComplete': false,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (sendVerification) {
      await user.sendEmailVerification();
    }

    // Return fresh profile
    final doc = await _usersRef.doc(user.uid).get();
    return UserProfile.fromMap(doc.data()!);
  }

  /// Sign in and ensure the profile doc exists; bump lastLogin
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-null', message: 'Login failed');
    }

    // Ensure profile doc & update lastLogin
    await _usersRef.doc(user.uid).set({
      'uid': user.uid,
      'email': user.email ?? email,
      'name': user.displayName ?? '',
      'photoUrl': user.photoURL,
      'phone': user.phoneNumber,
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final doc = await _usersRef.doc(user.uid).get();
    return UserProfile.fromMap(doc.data()!);
  }

  /// ---------------------------
  /// GOOGLE SIGN-IN
  /// ---------------------------

  Future<UserProfile> signInWithGoogle() async {
    UserCredential cred;

    if (kIsWeb) {
      // Web: use Firebase Auth popup flow
      final googleProvider = GoogleAuthProvider();
      cred = await _auth.signInWithPopup(googleProvider);
    } else {
      // Mobile/desktop: google_sign_in v7 flow
      // (Optional) initialize once if you haven't yet; safe to call here.
      await GoogleSignIn.instance.initialize();

      // Start interactive auth
      final account = await GoogleSignIn.instance.authenticate();

      // Get tokens (v7: ID token is what you use for Firebase)
      final googleAuth = account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
            code: 'no-id-token', message: 'Missing Google ID token.');
      }

      // Create Firebase credential using only the ID token
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      cred = await _auth.signInWithCredential(credential);
    }

    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
          code: 'user-null', message: 'Google sign-in failed');
    }

    // Upsert profile & bump lastLogin (merge keeps any existing fields)
    await _usersRef.doc(user.uid).set({
      'uid': user.uid,
      'email': user.email ?? '',
      'name': (user.displayName ?? '').trim(),
      'photoUrl': user.photoURL,
      'phone': user.phoneNumber,
      'onboardingComplete': false,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final doc = await _usersRef.doc(user.uid).get();
    return UserProfile.fromMap(doc.data()!);
  }

  /// ---------------------------
  /// SIGN OUT
  /// ---------------------------

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        // google_sign_in v7 singleton
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // no-op
      }
    }
    await _auth.signOut();
  }
}
