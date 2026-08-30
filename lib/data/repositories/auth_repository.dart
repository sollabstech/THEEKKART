import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../mock/mock_delay.dart';
import '../services/firebase_auth_service.dart';

/// Provider-neutral authenticated identity handed to the app after sign-in.
class AuthUser {
  final String uid;
  final String? phone;
  final String? name;
  final String? email;
  final String? photoUrl;

  const AuthUser({
    required this.uid,
    this.phone,
    this.name,
    this.email,
    this.photoUrl,
  });
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// Single entry point for authentication. Controllers talk to this, never to
/// FirebaseAuth directly.
class AuthRepository {
  AuthRepository({FirebaseAuthService? service})
      : _service = service ?? FirebaseAuthService();

  final FirebaseAuthService _service;

  String? _verificationId;
  int? _resendToken;
  String? _pendingPhone;
  final _authStateController = StreamController<String?>.broadcast();

  /// Emits the current uid (or null when signed out).
  Stream<String?> get authState => _authStateController.stream;

  String? get currentUid {
    if (AppConstants.useMockBackend) return _mockUid;
    return _service.currentUser?.uid;
  }

  String? _mockUid;
  String? get pendingPhone => _pendingPhone;

  bool get isSignedIn => currentUid != null;

  // ---------------------------------------------------------------------------
  // Phone / OTP
  // ---------------------------------------------------------------------------

  /// Sends an SMS code to [phoneE164] (e.g. `+919812345678`).
  /// Returns once the code has been dispatched.
  Future<void> sendOtp(String phoneE164, {bool isResend = false}) async {
    _pendingPhone = phoneE164;

    if (AppConstants.useMockBackend) {
      await mockGap();
      _verificationId = 'mock-verification-id';
      return;
    }

    final completer = Completer<void>();
    await _service.verifyPhone(
      phoneE164: phoneE164,
      resendToken: isResend ? _resendToken : null,
      onCodeSent: (handle) {
        _verificationId = handle.verificationId;
        _resendToken = handle.resendToken;
        if (!completer.isCompleted) completer.complete();
      },
      onFailed: (message) {
        if (!completer.isCompleted) completer.completeError(AuthException(message));
      },
    );
    return completer.future;
  }

  /// Confirms the SMS [code] and returns the signed-in identity.
  Future<AuthUser> confirmOtp(String code) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      if (code != AppConstants.mockOtpCode) {
        throw AuthException(
            'Incorrect code. Use ${AppConstants.mockOtpCode} in demo mode.');
      }
      final phone = _pendingPhone ?? '';
      _mockUid = 'mock_${phone.replaceAll(RegExp(r'\D'), '')}';
      _authStateController.add(_mockUid);
      return AuthUser(uid: _mockUid!, phone: phone);
    }

    final vid = _verificationId;
    if (vid == null) {
      throw AuthException('Your session expired. Request a new code.');
    }
    try {
      final cred =
          await _service.confirmOtp(verificationId: vid, smsCode: code);
      final u = cred.user!;
      _authStateController.add(u.uid);
      return AuthUser(uid: u.uid, phone: u.phoneNumber);
    } catch (e) {
      throw AuthException('Incorrect or expired code. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Google
  // ---------------------------------------------------------------------------

  Future<AuthUser> signInWithGoogle() async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      _mockUid = 'mock_google_user';
      _authStateController.add(_mockUid);
      return const AuthUser(
        uid: 'mock_google_user',
        name: 'Test Customer',
        email: 'test.customer@gmail.com',
        photoUrl: 'https://loremflickr.com/200/200/portrait?lock=7',
      );
    }

    try {
      final cred = await _service.signInWithGoogle();
      final u = cred.user!;
      _authStateController.add(u.uid);
      return AuthUser(
        uid: u.uid,
        name: u.displayName,
        email: u.email,
        phone: u.phoneNumber,
        photoUrl: u.photoURL,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Google sign-in failed. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------

  Future<void> signOut() async {
    if (AppConstants.useMockBackend) {
      _mockUid = null;
      _pendingPhone = null;
      _verificationId = null;
      _authStateController.add(null);
      return;
    }
    await _service.signOut();
    _authStateController.add(null);
  }

  void dispose() => _authStateController.close();
}
