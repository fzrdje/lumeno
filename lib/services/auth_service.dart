import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:lumeno/services/media_service.dart';

class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authChanges => _auth.authStateChanges();

  static Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  static Future<void> signUp(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _createProfile(user, name.trim());
    await user.sendEmailVerification();
  }

  static Future<void> signInWithGoogle() async {
    final cred = await _auth.signInWithProvider(GoogleAuthProvider());
    final user = cred.user!;
    if (cred.additionalUserInfo?.isNewUser ?? false) {
      await _createProfile(user, user.displayName ?? '');
    }
  }

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<void> resendVerification() async =>
      _auth.currentUser?.sendEmailVerification();

  static Future<void> signOut() => _auth.signOut();

  /// True if the user signed up with email + password (not Google).
  static bool get usesPassword =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;

  /// Confirms who the user is, then deletes all their data and the account.
  static Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser!;

    // Firebase requires a fresh sign-in before deleting an account.
    if (password != null) {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
    } else {
      await user.reauthenticateWithProvider(GoogleAuthProvider());
    }

    await MediaService.deleteAllForCurrentUser();

    final userDoc = _db.collection('users').doc(user.uid);
    for (final name in const ['dayLogs', 'moodDays', 'journal']) {
      final snap = await userDoc.collection(name).get();
      for (var i = 0; i < snap.docs.length; i += 400) {
        final batch = _db.batch();
        for (final d in snap.docs.skip(i).take(400)) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    }
    await userDoc.delete();
    await user.delete();
  }

  static Future<void> _createProfile(User user, String name) =>
      _db.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'defaultCycle': 28,
        'defaultPeriod': 5,
      }, SetOptions(merge: true));

  static String messageFor(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return "That email address doesn't look right.";
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Wrong email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'network-request-failed':
          return 'No internet connection. Please try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'requires-recent-login':
          return 'For your security, please sign out, sign in again, then try again.';
        case 'user-mismatch':
          return 'Please choose the same Google account you signed in with.';
        case 'web-context-canceled':
        case 'canceled':
          return 'Sign-in was cancelled.';
      }
      return e.message ?? 'Something went wrong. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}