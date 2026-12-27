import 'dart:io';
import 'package:drift/drift.dart' show Value;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/app_database.dart';
import 'backup_crypto.dart';
import 'key_manager.dart';

class AutoBackupService {
  static const weeklyInterval = Duration(days: 7);
  static const _filePrefix = 'vaultledger_autobackup_';
  static const _fileSuffix = '.vledger.json';

  Future<Directory> _resolveBackupDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'auto_backups'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File?> getLatestBackupFile() async {
    final dir = await _resolveBackupDir();
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) {
          final name = p.basename(f.path);
          return name.startsWith(_filePrefix) && name.endsWith(_fileSuffix);
        })
        .toList();
    if (files.isEmpty) return null;
    files.sort((a, b) => b.path.compareTo(a.path));
    return files.first;
  }

  Future<File> runBackup(AppDatabase db) async {
    final raw = await db.exportRawMap();
    final key = await KeyManager.getOrCreateAutoBackupKey();
    final encrypted = await BackupCrypto.encryptAutoBackup(raw, key);
    final dir = await _resolveBackupDir();
    final now = DateTime.now();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(now);
    final target = File(p.join(dir.path, '$_filePrefix$stamp$_fileSuffix'));
    await target.writeAsString(encrypted, flush: true);

    // Delete all previous backup files so only the latest encrypted backup remains.
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path != target.path) {
        final name = p.basename(entity.path);
        if (name.startsWith(_filePrefix) && name.endsWith(_fileSuffix)) {
          await entity.delete();
        }
      }
    }

    await db.updateSettings(
      AppSettingsCompanion(lastAutoBackupAt: Value(now)),
    );
    return target;
  }

  Future<File?> runIfDue(AppDatabase db, AppSetting settings) async {
    if (!settings.onboardingCompleted || !settings.autoBackupEnabled) {
      return null;
    }
    final last = settings.lastAutoBackupAt;
    if (last != null && DateTime.now().difference(last) < weeklyInterval) {
      return null;
    }
    return runBackup(db);
  }

  Future<void> clearAll() async {
    final dir = await _resolveBackupDir();
    if (dir.existsSync()) {
      for (final entity in dir.listSync()) {
        if (entity is File) {
          await entity.delete();
        }
      }
    }
  }
}
