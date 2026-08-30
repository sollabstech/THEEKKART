import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Result of starting a phone-number verification.
class PhoneVerificationHandle {
  final String verificationId;
  final int? resendToken;
  const PhoneVerificationHandle(this.verificationId, this.resendToken);
}

/// Wraps [FirebaseAuth] for mobile-OTP and Google sign-in.
///
/// Only used on the live-data path. `AuthRepository` short-circuits to a
/// simulated flow while `AppConstants.useMockBackend` is true, so this file is
/// never exercised until Firebase is configured — but it is real code, not a
/// stub, so wiring Firebase is just flipping the flag.
class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _injected = auth;

  // Lazy so `FirebaseAuth.instance` is never touched on the mock backend.
  final FirebaseAuth? _injected;
  FirebaseAuth get _auth => _injected ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Kicks off SMS verification. On Android the code may auto-retrieve, in
  /// which case [onAutoVerified] fires with a ready credential.
  Future<void> verifyPhone({
    required String phoneE164,
    required void Function(PhoneVerificationHandle handle) onCodeSent,
    required void Function(String message) onFailed,
    void Function(PhoneAuthCredential credential)? onAutoVerified,
    int? resendToken,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      timeout: timeout,
      forceResendingToken: resendToken,
      verificationCompleted: (credential) => onAutoVerified?.call(credential),
      verificationFailed: (e) => onFailed(e.message ?? 'Verification failed'),
      codeSent: (verificationId, token) =>
          onCodeSent(PhoneVerificationHandle(verificationId, token)),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<UserCredential> confirmOtp({
    required String verificationId,
    required String smsCode,
  }) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInWithPhoneCredential(
          PhoneAuthCredential credential) =>
      _auth.signInWithCredential(credential);

  /// Google sign-in via google_sign_in 7.x + Firebase credential exchange.
  Future<UserCredential> signInWithGoogle({String? serverClientId}) async {
    final google = GoogleSignIn.instance;
    await google.initialize(serverClientId: serverClientId);

    final account = await google.authenticate(scopeHint: const ['email']);
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google did not return an ID token.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      /* not signed in with Google – ignore */
    }
    await _auth.signOut();
  }

  Future<void> deleteAccount() => _auth.currentUser?.delete() ?? Future.value();
}
