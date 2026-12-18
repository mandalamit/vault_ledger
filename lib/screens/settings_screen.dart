import 'dart:io';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/app_database.dart';
import '../providers/vault_providers.dart';
import '../security/backup_crypto.dart';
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
            title: const Text('Default Privacy Mask (••••••)'),
            value: settings.privacyMaskEnabled,
            onChanged: (v) {
              ref.read(databaseProvider).updateSettings(
                    AppSettingsCompanion(privacyMaskEnabled: Value(v)),
                  );
              ref.read(privacyMaskSessionProvider.notifier).state = v;
            },
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.enhanced_encryption),
            title: const Text('Export Encrypted JSON Backup'),
            onTap: () => _exportEncrypted(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: const Text('Export Plain CSV'),
            onTap: () => _exportCsv(context, ref),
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

  Future<void> _importEncrypted(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null || !context.mounted) return;
    final pwd = await _askPassword(context, 'Enter Backup Password');
    if (pwd == null) return;
    try {
      final content = await File(path).readAsString();
      final map = await BackupCrypto.decryptJson(content, pwd);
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
      await ref.read(databaseProvider).wipeAllData();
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
