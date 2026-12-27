# VaultLedger

100% offline, privacy-first encrypted Net Worth Tracker for Android and iOS.

## Features

- **Offline Encrypted Database**: Local SQLite storage encrypted with **SQLCipher (AES-256)** and keys stored in Android Keystore / iOS Keychain (`flutter_secure_storage`).
- **App Lock & Privacy**: 4-digit in-app passcode plus native biometric authentication (**Face ID / Touch ID** on iOS, **BiometricPrompt** on Android) with a **30-second idle auto-lock**, plus independent privacy masks (Net Worth hidden by default and requires authentication to reveal; Expenses visible by default).
- **Expense Tracking**: Default landing screen for daily expenses with customizable categories (pre-seeded with Food, Rent, Shopping, Entertainment, Travel, Bills & Utilities, Health, Other), monthly breakdown charts, and 6-month spending trends.
- **Net Worth Tracking**: Track assets and liabilities, record periodic snapshots, and view trends over time.
- **Encrypted Backup & Export**:
  - **Automatic Weekly Local Backup**: Saves an AES-256-GCM encrypted backup once every 7 days and deletes previous auto-backup files so only the latest remains.
  - Export and restore password-protected **AES-256-GCM / PBKDF2** encrypted JSON backups (`.vledger.json`).
  - Export plain **CSV** (`vaultledger_export.csv` for net worth, `vaultledger_expenses.csv` for expenses) with formula-injection escaping.

## Test Builds

- **Android APK**: [dist/VaultLedger-android.apk](dist/VaultLedger-android.apk) is included in this repository for direct installation and testing on Android devices.
- **iOS Build**: The test `.ipa` artifact was removed from `dist/` because iOS requires an Apple Developer provisioning profile (Ad Hoc / TestFlight) or Xcode sideloading to install on external devices. Build from source on macOS with:
  ```bash
  flutter build ios --release
  ```

## Development

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```
