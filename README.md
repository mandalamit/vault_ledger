# VaultLedger

100% offline, privacy-first encrypted Net Worth Tracker for Android and iOS.

## Features

- **Offline Encrypted Database**: Local SQLite storage encrypted with **SQLCipher (AES-256)** and keys stored in Android Keystore / iOS Keychain (`flutter_secure_storage`).
- **App Lock**: 4-digit in-app passcode plus native biometric authentication (**Face ID / Touch ID** on iOS, **BiometricPrompt** on Android) with automatic lock on background/resume.
- **Net Worth Tracking**: Track assets and liabilities, record periodic snapshots, and view trends over time.
- **Encrypted Backup & Export**:
  - Export and restore password-protected **AES-256-GCM / PBKDF2** encrypted JSON backups (`.vledger.json`).
  - Export plain **CSV** (`vaultledger_export.csv`) with formula-injection escaping.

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
