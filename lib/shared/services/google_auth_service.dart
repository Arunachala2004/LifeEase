import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  GoogleAuthService._();

  static final GoogleAuthService instance = GoogleAuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _initialized = false;
  bool _streamAttached = false;

  final ValueNotifier<GoogleSignInAccount?> currentUser =
      ValueNotifier<GoogleSignInAccount?>(null);

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }

    await _googleSignIn.initialize();
    _initialized = true;

    if (!_streamAttached) {
      _googleSignIn.authenticationEvents.listen((event) {
        switch (event) {
          case GoogleSignInAuthenticationEventSignIn():
            currentUser.value = event.user;
          case GoogleSignInAuthenticationEventSignOut():
            currentUser.value = null;
        }
      });
      _streamAttached = true;
    }
  }

  Future<void> restoreSession() async {
    await _ensureInitialized();

    if (currentUser.value != null) {
      return;
    }

    final attempt = _googleSignIn.attemptLightweightAuthentication();
    if (attempt != null) {
      final user = await attempt;
      currentUser.value = user;
    }
  }

  Future<GoogleSignInAccount?> signIn() async {
    await _ensureInitialized();
    final user = await _googleSignIn.authenticate();
    currentUser.value = user;
    return user;
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await _googleSignIn.signOut();
    currentUser.value = null;
  }
}
