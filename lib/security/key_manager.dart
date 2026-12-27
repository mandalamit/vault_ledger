import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class KeyManager {
  static const _storageKey = 'vaultledger_sqlcipher_key_v1';
  static const _autoBackupStorageKey = 'vaultledger_auto_backup_key_v1';

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    mOptions: MacOsOptions(useDataProtectionKeyChain: false),
  );

  /// Generates and stores a persistent 256-bit key in iOS/macOS Keychain or Android Keystore.
  static Future<String> getOrCreateDatabaseKey() => _getOrCreateHexKey(_storageKey);

  /// Generates and stores a persistent 256-bit key for automatic local encrypted backups.
  static Future<String> getOrCreateAutoBackupKey() =>
      _getOrCreateHexKey(_autoBackupStorageKey);

  static Future<String> _getOrCreateHexKey(String storageKey) async {
    final existing = await _storage.read(key: storageKey);
    if (existing != null && existing.length == 64) {
      return existing;
    }
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final hexKey = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: storageKey, value: hexKey);
    return hexKey;
  }
}
