import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

class BackupCrypto {
  static const _format = 'VAULTLEDGER_ENCRYPTED_BACKUP';
  static const _iterations = 120000;

  static Future<String> encryptJson(Map<String, dynamic> payload, String password) async {
    if (password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final nonce = List<int>.generate(12, (_) => random.nextInt(256));

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKeyFromPassword(password: password, nonce: salt);

    final aesGcm = AesGcm.with256bits();
    final secretBox = await aesGcm.encrypt(
      utf8.encode(jsonEncode(payload)),
      secretKey: secretKey,
      nonce: nonce,
    );

    final combined = [...secretBox.cipherText, ...secretBox.mac.bytes];
    return const JsonEncoder.withIndent('  ').convert({
      'format': _format,
      'version': 1,
      'kdf': 'PBKDF2WithHmacSHA256',
      'iterations': _iterations,
      'cipher': 'AES-256-GCM',
      'salt': base64Encode(salt),
      'iv': base64Encode(nonce),
      'ciphertext': base64Encode(combined),
    });
  }

  static Future<Map<String, dynamic>> decryptJson(String rawText, String password) async {
    final envelope = jsonDecode(rawText) as Map<String, dynamic>;
    if (envelope['format'] != _format) {
      throw const FormatException('Unrecognized VaultLedger backup file.');
    }
    final iterations = (envelope['iterations'] as int? ?? _iterations).clamp(10000, 500000);
    final salt = base64Decode(envelope['salt'] as String);
    final nonce = base64Decode(envelope['iv'] as String);
    final combined = base64Decode(envelope['ciphertext'] as String);
    if (combined.length <= 16) throw const FormatException('Corrupted backup payload.');

    final cipherText = combined.sublist(0, combined.length - 16);
    final mac = Mac(combined.sublist(combined.length - 16));

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKeyFromPassword(password: password, nonce: salt);

    final aesGcm = AesGcm.with256bits();
    final clearBytes = await aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: secretKey,
    );
    return jsonDecode(utf8.decode(clearBytes)) as Map<String, dynamic>;
  }
}
