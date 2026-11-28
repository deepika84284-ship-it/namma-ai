import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class NammaAuthResult {
  const NammaAuthResult({
    required this.ok,
    this.cancelled = false,
    this.user,
    this.errorMessage,
  });

  final bool ok;
  final bool cancelled;
  final User? user;
  final String? errorMessage;
}

/// Firebase Authentication + Google Sign-In service for Namma AI.
/// Handles login, logout, cancellation, duplicate-safe sessions, and JWT retrieval.
class NammaAuthService {
  static bool _googleInitialized = false;

  static bool get isFirebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static User? get currentUser {
    if (!isFirebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  static String? get currentUserId => currentUser?.uid;

  static Stream<User?> get authStateChanges {
    if (!isFirebaseReady) return const Stream<User?>.empty();
    try {
      return FirebaseAuth.instance.authStateChanges();
    } catch (_) {
      return const Stream<User?>.empty();
    }
  }

  static Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } catch (e) {
      debugPrint('Failed to get Firebase ID token: $e');
      return null;
    }
  }

  static Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  /// Signs in using Google Sign-In and authenticates with Firebase Auth.
  static Future<NammaAuthResult> signInWithGoogle() async {
    if (!isFirebaseReady) {
      try {
        await Firebase.initializeApp();
      } catch (e) {
        return NammaAuthResult(
          ok: false,
          errorMessage: 'Firebase is not initialized: $e',
        );
      }
    }

    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        return const NammaAuthResult(
          ok: false,
          errorMessage: 'Google Sign-In did not return an ID token.',
        );
      }

      String? accessToken;
      try {
        final authz = await account.authorizationClient.authorizationForScopes(
          const ['email', 'profile'],
        );
        accessToken = authz?.accessToken;
      } catch (_) {}

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);

      return NammaAuthResult(ok: true, user: userCred.user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const NammaAuthResult(
          ok: false,
          cancelled: true,
          errorMessage: 'Google sign-in cancelled.',
        );
      }
      return NammaAuthResult(
        ok: false,
        errorMessage: 'Google sign-in failed (${e.code.name}): ${e.description ?? e}',
      );
    } on FirebaseAuthException catch (e) {
      return NammaAuthResult(
        ok: false,
        errorMessage: e.message ?? 'Firebase authentication failed (${e.code}).',
      );
    } catch (e) {
      return NammaAuthResult(
        ok: false,
        errorMessage: 'Sign-in error: $e',
      );
    }
  }

  /// Signs out from both Google Sign-In and Firebase Auth.
  static Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    try {
      if (isFirebaseReady) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
  }
}
