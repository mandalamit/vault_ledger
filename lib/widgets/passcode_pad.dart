import 'package:material_ui/material_ui.dart';
import '../security/biometric_service.dart';
import '../security/passcode_service.dart';

class PasscodePad extends StatelessWidget {
  final String entered;
  final int length;
  final String? errorText;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final Widget? bottomLeftAction;

  const PasscodePad({
    super.key,
    required this.entered,
    this.length = PasscodeService.passcodeLength,
    this.errorText,
    required this.onDigit,
    required this.onBackspace,
    this.bottomLeftAction,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(length, (index) {
            final filled = index < entered.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? colorScheme.primary : Colors.transparent,
                border: Border.all(
                  color: errorText != null
                      ? colorScheme.error
                      : (filled ? colorScheme.primary : colorScheme.outline),
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 20,
          child: errorText == null
              ? null
              : Text(
                  errorText!,
                  style: TextStyle(color: colorScheme.error, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            children: [
              _row(['1', '2', '3']),
              const SizedBox(height: 12),
              _row(['4', '5', '6']),
              const SizedBox(height: 12),
              _row(['7', '8', '9']),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Center(child: bottomLeftAction),
                  ),
                  _digitButton(context, '0'),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: IconButton(
                      onPressed: entered.isEmpty ? null : onBackspace,
                      icon: const Icon(Icons.backspace_outlined),
                      tooltip: 'Delete',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(List<String> digits) {
    return Builder(
      builder: (context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: digits.map((d) => _digitButton(context, d)).toList(),
      ),
    );
  }

  Widget _digitButton(BuildContext context, String digit) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 68,
      height: 68,
      child: Material(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onDigit(digit),
          child: Center(
            child: Text(
              digit,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> showSetPasscodeSheet(
  BuildContext context,
  PasscodeService passcodeService, {
  String title = 'Set App Passcode',
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _SetPasscodeSheet(
      passcodeService: passcodeService,
      title: title,
    ),
  );
  return result == true;
}

class _SetPasscodeSheet extends StatefulWidget {
  final PasscodeService passcodeService;
  final String title;

  const _SetPasscodeSheet({
    required this.passcodeService,
    required this.title,
  });

  @override
  State<_SetPasscodeSheet> createState() => _SetPasscodeSheetState();
}

class _SetPasscodeSheetState extends State<_SetPasscodeSheet> {
  String? _firstPin;
  String _current = '';
  String? _error;
  bool _saving = false;

  Future<void> _onDigit(String digit) async {
    if (_saving || _current.length >= PasscodeService.passcodeLength) return;
    setState(() {
      _error = null;
      _current += digit;
    });
    if (_current.length < PasscodeService.passcodeLength) return;

    if (_firstPin == null) {
      setState(() {
        _firstPin = _current;
        _current = '';
      });
      return;
    }

    if (_current != _firstPin) {
      setState(() {
        _firstPin = null;
        _current = '';
        _error = 'Passcodes did not match. Try again.';
      });
      return;
    }

    setState(() => _saving = true);
    await widget.passcodeService.setPasscode(_current);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isConfirm = _firstPin != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isConfirm ? 'Confirm App Passcode' : widget.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            isConfirm
                ? 'Re-enter your ${PasscodeService.passcodeLength}-digit passcode'
                : 'Choose a ${PasscodeService.passcodeLength}-digit passcode to unlock VaultLedger',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          PasscodePad(
            entered: _current,
            errorText: _error,
            onDigit: _onDigit,
            onBackspace: () {
              if (_current.isEmpty || _saving) return;
              setState(() => _current = _current.substring(0, _current.length - 1));
            },
            bottomLeftAction: TextButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> showVerifyPasscodeSheet(
  BuildContext context,
  PasscodeService passcodeService, {
  String title = 'Enter Current Passcode',
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _VerifyPasscodeSheet(
      passcodeService: passcodeService,
      title: title,
    ),
  );
  return result == true;
}

class _VerifyPasscodeSheet extends StatefulWidget {
  final PasscodeService passcodeService;
  final String title;

  const _VerifyPasscodeSheet({
    required this.passcodeService,
    required this.title,
  });

  @override
  State<_VerifyPasscodeSheet> createState() => _VerifyPasscodeSheetState();
}

class _VerifyPasscodeSheetState extends State<_VerifyPasscodeSheet> {
  String _current = '';
  String? _error;
  bool _checking = false;

  Future<void> _onDigit(String digit) async {
    if (_checking || _current.length >= PasscodeService.passcodeLength) return;
    setState(() {
      _error = null;
      _current += digit;
    });
    if (_current.length < PasscodeService.passcodeLength) return;

    setState(() => _checking = true);
    final ok = await widget.passcodeService.verifyPasscode(_current);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _checking = false;
        _current = '';
        _error = 'Incorrect passcode. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('Enter your 4-digit passcode to continue'),
          const SizedBox(height: 24),
          PasscodePad(
            entered: _current,
            errorText: _error,
            onDigit: _onDigit,
            onBackspace: () {
              if (_current.isEmpty || _checking) return;
              setState(() => _current = _current.substring(0, _current.length - 1));
            },
            bottomLeftAction: TextButton(
              onPressed: _checking ? null : () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> authenticateToReveal(
  BuildContext context, {
  required BiometricService bioService,
  required PasscodeService passcodeService,
  String reason = 'Authenticate to reveal hidden amounts',
}) async {
  final deviceSupported = await bioService.isDeviceSupported();
  if (deviceSupported) {
    final bioOk = await bioService.authenticate(reason: reason);
    if (bioOk) return true;
  }

  final hasPasscode = await passcodeService.hasPasscode();
  if (hasPasscode && context.mounted) {
    return showVerifyPasscodeSheet(
      context,
      passcodeService,
      title: 'Authenticate to Reveal',
    );
  }

  if (!deviceSupported && !hasPasscode && context.mounted) {
    return showSetPasscodeSheet(
      context,
      passcodeService,
      title: 'Set Passcode to Protect Privacy',
    );
  }

  return false;
}
