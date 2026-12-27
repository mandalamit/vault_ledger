import 'dart:io';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../security/backup_crypto.dart';
import '../security/key_manager.dart';
import '../utils/money_formatter.dart';
import '../widgets/passcode_pad.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    if (settings == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Local Backup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Base Currency'),
            trailing: DropdownButton<String>(
              value: settings.baseCurrency,
              underline: const SizedBox.shrink(),
              items: CurrencySpec.supported
                  .map((c) => DropdownMenuItem(value: c.code, child: Text('${c.symbol.trim()} ${c.code}')))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(databaseProvider).updateSettings(
                        AppSettingsCompanion(baseCurrency: Value(v)),
                      );
                }
              },
            ),
          ),
          SwitchListTile(
            title: const Text('Biometric & Passcode Lock'),
            subtitle: const Text('Require Face ID / Biometrics or 4-digit app passcode'),
            value: settings.biometricLockEnabled,
            onChanged: (v) => _toggleLock(context, ref, v),
          ),
          if (settings.biometricLockEnabled)
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: const Text('Set / Change App Passcode'),
              onTap: () => _changePasscode(context, ref),
            ),
          SwitchListTile(
            title: const Text('Hide Net Worth by Default (••••••)'),
            subtitle: const Text('Requires authentication each time to reveal'),
            value: settings.hideNetWorthByDefault,
            onChanged: (v) => _toggleNetWorthPrivacyDefault(context, ref, v),
          ),
          SwitchListTile(
            title: const Text('Hide Expenses by Default (••••••)'),
            subtitle: const Text('Independent from Net Worth privacy'),
            value: settings.hideExpensesByDefault,
            onChanged: (v) => _toggleExpensePrivacyDefault(context, ref, v),
          ),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Automatic Weekly Backup'),
            subtitle: Text(
              settings.lastAutoBackupAt == null
                  ? 'Saves one encrypted local backup every 7 days'
                  : 'Last backup: ${DateFormat('dd MMM yyyy, HH:mm').format(settings.lastAutoBackupAt!)}',
            ),
            value: settings.autoBackupEnabled,
            onChanged: (v) => ref.read(databaseProvider).updateSettings(
                  AppSettingsCompanion(autoBackupEnabled: Value(v)),
                ),
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Run Weekly Backup Now'),
            subtitle: const Text('Replaces any previous auto-backup file'),
            onTap: () => _runAutoBackupNow(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore Latest Auto Backup'),
            onTap: () => _restoreLatestAutoBackup(context, ref),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.enhanced_encryption),
            title: const Text('Export Encrypted JSON Backup'),
            onTap: () => _exportEncrypted(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: const Text('Export Net Worth CSV'),
            onTap: () => _exportCsv(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Export Expenses CSV'),
            onTap: () => _exportExpensesCsv(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.file_upload),
            title: const Text('Import Encrypted JSON Backup'),
            onTap: () => _importEncrypted(context, ref),
          ),
          const Divider(height: 32),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Theme.of(context).colorScheme.error),
            title: Text(
              'Wipe All Local Data',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () => _confirmWipe(context, ref),
          ),
        ],
      ),
    );
  }

  Rect _shareOrigin(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final box = context.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.size.width > 0 && box.size.height > 0) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      final clipped = rect.intersect(Offset.zero & size);
      if (!clipped.isEmpty && clipped.width >= 1 && clipped.height >= 1) {
        return Rect.fromCenter(center: clipped.center, width: 1, height: 1);
      }
    }
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );
  }

  Future<void> _shareExportFile(
    BuildContext context, {
    required String fileName,
    required String contents,
    required String mimeType,
    required String subject,
  }) async {
    final origin = _shareOrigin(context);
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(contents, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType, name: fileName)],
      subject: subject,
      sharePositionOrigin: origin,
    );
  }

  Future<void> _exportEncrypted(BuildContext context, WidgetRef ref) async {
    final pwd = await _askPassword(context, 'Set Backup Password (min 6 chars)');
    if (pwd == null || !context.mounted) return;
    if (pwd.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup password must be at least 6 characters.')),
      );
      return;
    }
    try {
      final raw = await ref.read(databaseProvider).exportRawMap();
      final encrypted = await BackupCrypto.encryptJson(raw, pwd);
      if (!context.mounted) return;
      await _shareExportFile(
        context,
        fileName: 'vaultledger_backup.vledger.json',
        contents: encrypted,
        mimeType: 'application/json',
        subject: 'VaultLedger Encrypted Backup',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export encrypted backup: $e')),
        );
      }
    }
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    try {
      final csv = await ref.read(databaseProvider).exportPlainCsv();
      if (!context.mounted) return;
      await _shareExportFile(
        context,
        fileName: 'vaultledger_export.csv',
        contents: csv,
        mimeType: 'text/csv',
        subject: 'VaultLedger CSV Export',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export CSV: $e')),
        );
      }
    }
  }

  Future<void> _exportExpensesCsv(BuildContext context, WidgetRef ref) async {
    try {
      final csv = await ref.read(databaseProvider).exportExpensesCsv();
      if (!context.mounted) return;
      await _shareExportFile(
        context,
        fileName: 'vaultledger_expenses.csv',
        contents: csv,
        mimeType: 'text/csv',
        subject: 'VaultLedger Expenses CSV',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export expenses CSV: $e')),
        );
      }
    }
  }

  Future<void> _importEncrypted(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null || !context.mounted) return;
    try {
      final content = await File(path).readAsString();
      final Map<String, dynamic> map;
      if (BackupCrypto.isAutoBackupEnvelope(content)) {
        final key = await KeyManager.getOrCreateAutoBackupKey();
        map = await BackupCrypto.decryptAutoBackup(content, key);
      } else {
        if (!context.mounted) return;
        final pwd = await _askPassword(context, 'Enter Backup Password');
        if (pwd == null) return;
        map = await BackupCrypto.decryptJson(content, pwd);
      }
      await ref.read(databaseProvider).restoreFromRawMap(map);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Encrypted backup restored.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect password or invalid backup file.')),
        );
      }
    }
  }

  Future<String?> _askPassword(BuildContext context, String title) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, obscureText: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Continue')),
        ],
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Wipe All Local Data?'),
        content: const Text('This permanently deletes all accounts and snapshots from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
        ],
      ),
    );
    if (step1 != true || !context.mounted) return;

    final confirmCtrl = TextEditingController();
    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Final Confirmation'),
        content: TextField(
          controller: confirmCtrl,
          decoration: const InputDecoration(labelText: 'Type WIPE to erase everything'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, confirmCtrl.text.trim().toUpperCase() == 'WIPE'),
            child: const Text('Erase Everything'),
          ),
        ],
      ),
    );
    if (step2 == true) {
      await ref.read(passcodeServiceProvider).clearPasscode();
      await ref.read(autoBackupServiceProvider).clearAll();
      await ref.read(databaseProvider).wipeAllData();
    }
  }

  Future<void> _toggleNetWorthPrivacyDefault(
    BuildContext context,
    WidgetRef ref,
    bool hideByDefault,
  ) async {
    if (!hideByDefault) {
      final ok = await authenticateToReveal(
        context,
        bioService: ref.read(biometricServiceProvider),
        passcodeService: ref.read(passcodeServiceProvider),
        reason: 'Authenticate to show Net Worth by default',
      );
      if (!ok) return;
    }
    await ref.read(databaseProvider).updateSettings(
          AppSettingsCompanion(hideNetWorthByDefault: Value(hideByDefault)),
        );
    ref.read(netWorthPrivacyHiddenProvider.notifier).state = hideByDefault;
  }

  Future<void> _toggleExpensePrivacyDefault(
    BuildContext context,
    WidgetRef ref,
    bool hideByDefault,
  ) async {
    if (!hideByDefault) {
      final ok = await authenticateToReveal(
        context,
        bioService: ref.read(biometricServiceProvider),
        passcodeService: ref.read(passcodeServiceProvider),
        reason: 'Authenticate to show Expenses by default',
      );
      if (!ok) return;
    }
    await ref.read(databaseProvider).updateSettings(
          AppSettingsCompanion(hideExpensesByDefault: Value(hideByDefault)),
        );
    ref.read(expensePrivacyHiddenProvider.notifier).state = hideByDefault;
  }

  Future<void> _runAutoBackupNow(BuildContext context, WidgetRef ref) async {
    try {
      final file = await ref
          .read(autoBackupServiceProvider)
          .runBackup(ref.read(databaseProvider));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved weekly backup: ${p.basename(file.path)}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Auto-backup failed: $e')),
        );
      }
    }
  }

  Future<void> _restoreLatestAutoBackup(BuildContext context, WidgetRef ref) async {
    try {
      final file = await ref.read(autoBackupServiceProvider).getLatestBackupFile();
      if (file == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No automatic backup found yet.')),
          );
        }
        return;
      }
      final content = await file.readAsString();
      final key = await KeyManager.getOrCreateAutoBackupKey();
      final map = await BackupCrypto.decryptAutoBackup(content, key);
      await ref.read(databaseProvider).restoreFromRawMap(map);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restored ${p.basename(file.path)}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to restore auto-backup: $e')),
        );
      }
    }
  }

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, bool enable) async {
    final passcodeService = ref.read(passcodeServiceProvider);
    final bioService = ref.read(biometricServiceProvider);

    if (enable) {
      final hasPasscode = await passcodeService.hasPasscode();
      if (!hasPasscode) {
        if (!context.mounted) return;
        final created = await showSetPasscodeSheet(context, passcodeService);
        if (!created) return;
      }
      await ref.read(databaseProvider).updateSettings(
            const AppSettingsCompanion(biometricLockEnabled: Value(true)),
          );
      return;
    }

    var verified = false;
    final hasPasscode = await passcodeService.hasPasscode();
    if (await bioService.isDeviceSupported()) {
      verified = await bioService.authenticate(reason: 'Authenticate to disable VaultLedger lock');
    }
    if (!verified && hasPasscode && context.mounted) {
      verified = await showVerifyPasscodeSheet(
        context,
        passcodeService,
        title: 'Verify Passcode to Disable Lock',
      );
    }
    if (!verified && !hasPasscode && !(await bioService.isDeviceSupported())) {
      verified = true;
    }
    if (!verified) return;

    await ref.read(databaseProvider).updateSettings(
          const AppSettingsCompanion(biometricLockEnabled: Value(false)),
        );
  }

  Future<void> _changePasscode(BuildContext context, WidgetRef ref) async {
    final passcodeService = ref.read(passcodeServiceProvider);
    final hasPasscode = await passcodeService.hasPasscode();
    if (hasPasscode) {
      if (!context.mounted) return;
      final ok = await showVerifyPasscodeSheet(context, passcodeService);
      if (!ok || !context.mounted) return;
    }
    if (!context.mounted) return;
    final updated = await showSetPasscodeSheet(
      context,
      passcodeService,
      title: hasPasscode ? 'Change App Passcode' : 'Set App Passcode',
    );
    if (updated && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App passcode updated.')),
      );
    }
  }
}
