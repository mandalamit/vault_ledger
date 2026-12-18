import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  bool _isAuthenticating = false;

  bool get isAuthenticating => _isAuthenticating;

  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return const [];
    }
  }

  Future<bool> authenticate({String reason = 'Authenticate to unlock VaultLedger'}) async {
    if (_isAuthenticating) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;
      _isAuthenticating = true;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // Allows Face ID / Touch ID / Fingerprint or device PIN fallback
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }
}
