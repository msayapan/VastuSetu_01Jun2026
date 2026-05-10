import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/auth/auth_state.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/vs_button.dart';

/// 6-digit OTP entry. Auto-advances between fields, supports paste, and
/// submits automatically once all six digits are entered.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({required this.identifier, super.key});

  final String identifier;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _digits = 6;
  static const int _resendSeconds = 30;

  final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(_digits, (_) => TextEditingController());
  final List<FocusNode> _focuses =
      List<FocusNode>.generate(_digits, (_) => FocusNode());

  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focuses.first.requestFocus(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode f in _focuses) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    setState(() => _secondsLeft = _resendSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  String get _code => _controllers.map((TextEditingController c) => c.text).join();

  Future<void> _verify() async {
    if (_code.length != _digits) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await ref.read(authStateProvider.notifier).verifyOtp(otp: _code);
      if (!mounted) return;
      context.go(VsRoutes.home);
    } catch (_) {
      if (!mounted) return;
      context.showSnack('Invalid OTP. Please try again.');
      for (final TextEditingController c in _controllers) {
        c.clear();
      }
      _focuses.first.requestFocus();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      // Paste: split into individual cells.
      final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (int i = 0; i < _digits; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final int next = digits.length.clamp(0, _digits - 1);
      _focuses[next].requestFocus();
      if (digits.length >= _digits) _verify();
      return;
    }
    if (value.isNotEmpty && index < _digits - 1) {
      _focuses[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focuses[index - 1].requestFocus();
    }
    if (_code.length == _digits) _verify();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VsColors.background,
      appBar: AppBar(
        backgroundColor: VsColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(VsRoutes.login),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + context.bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Enter verification code',
                style: context.textTheme.headlineSmall?.copyWith(
                  color: VsColors.charcoal,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: VsColors.textSecondary,
                  ),
                  children: <InlineSpan>[
                    const TextSpan(text: 'We sent a 6-digit code to '),
                    TextSpan(
                      text: widget.identifier,
                      style: const TextStyle(
                        color: VsColors.charcoal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List<Widget>.generate(_digits, (int i) => _cell(i)),
              ),
              const SizedBox(height: 32),
              VsButton.primary(
                label: 'Verify',
                loading: _submitting,
                onPressed: _code.length == _digits ? _verify : null,
              ),
              const SizedBox(height: 16),
              Center(
                child: _secondsLeft > 0
                    ? Text(
                        'Resend code in ${_secondsLeft}s',
                        style: const TextStyle(color: VsColors.textMuted),
                      )
                    : TextButton(
                        onPressed: () {
                          _startTimer();
                          context.showSnack('A new OTP has been sent.');
                        },
                        child: const Text('Resend code'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(int i) {
    return SizedBox(
      width: 48,
      height: 56,
      child: TextField(
        controller: _controllers[i],
        focusNode: _focuses[i],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        autofillHints: const <String>[AutofillHints.oneTimeCode],
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: VsColors.charcoal,
        ),
        decoration: const InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (String v) => _onChanged(i, v),
      ),
    );
  }
}
