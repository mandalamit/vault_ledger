import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PasscodeService {
  static const int passcodeLength = 4;
  static const _storageKey = 'vaultledger_app_passcode_v1';
  static const _iterations = 10000;

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    mOptions: MacOsOptions(useDataProtectionKeyChain: false),
  );

  Future<bool> hasPasscode() async {
    final stored = await _storage.read(key: _storageKey);
    return stored != null && stored.isNotEmpty;
  }

  Future<void> setPasscode(String passcode) async {
    if (!RegExp('^\\d{$passcodeLength}\$').hasMatch(passcode)) {
      throw ArgumentError('Passcode must be $passcodeLength digits.');
    }
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _deriveHash(passcode, salt);
    final payload = jsonEncode({
      'v': 1,
      'salt': base64Encode(salt),
      'hash': base64Encode(hash),
    });
    await _storage.write(key: _storageKey, value: payload);
  }

  Future<bool> verifyPasscode(String passcode) async {
    if (!RegExp('^\\d{$passcodeLength}\$').hasMatch(passcode)) return false;
    final stored = await _storage.read(key: _storageKey);
    if (stored == null || stored.isEmpty) return false;

    try {
      final decoded = jsonDecode(stored) as Map<String, dynamic>;
      final salt = base64Decode(decoded['salt'] as String);
      final expectedHash = base64Decode(decoded['hash'] as String);
      final actualHash = await _deriveHash(passcode, salt);
      if (actualHash.length != expectedHash.length) return false;
      var diff = 0;
      for (var i = 0; i < actualHash.length; i++) {
        diff |= actualHash[i] ^ expectedHash[i];
      }
      return diff == 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearPasscode() async {
    await _storage.delete(key: _storageKey);
  }

  Future<List<int>> _deriveHash(String passcode, List<int> salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _iterations,
      bits: 256,
    );
    final key = await pbkdf2.deriveKeyFromPassword(
      password: passcode,
      nonce: salt,
    );
    return key.extractBytes();
  }
}
