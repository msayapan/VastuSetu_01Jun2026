import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/auth/auth_state.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/vs_button.dart';
import '../../../shared/widgets/vs_text_field.dart';

/// Email-or-phone + password login screen.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _submitting = false;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email or phone number';
    final bool looksLikeEmail = v.contains('@');
    if (looksLikeEmail) {
      final RegExp email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
      if (!email.hasMatch(v)) return 'Enter a valid email address';
    } else {
      final String digits = v.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length < 10) return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password';
    if ((value ?? '').length < 6) return 'Password must be at least 6 chars';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final bool otpRequired =
          await ref.read(authStateProvider.notifier).requestLogin(
                identifier: _identifier.text.trim(),
                password: _password.text,
              );
      if (!mounted) return;
      if (otpRequired) {
        context.push(VsRoutes.otp, extra: _identifier.text.trim());
      } else {
        context.go(VsRoutes.home);
      }
    } catch (e) {
      if (!mounted) return;
      context.showSnack('Sign-in failed. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VsColors.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + context.bottomInset,
            ),
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 16),
                Text(
                  'Welcome back',
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: VsColors.charcoal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sign in to continue your home search.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: VsColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: <Widget>[
                      VsTextField(
                        label: 'Email or phone',
                        controller: _identifier,
                        hintText: 'aarav@example.com or 98765 43210',
                        prefixIcon: Icons.alternate_email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.email,
                          AutofillHints.telephoneNumber,
                        ],
                        validator: _validateIdentifier,
                        onSubmitted: (_) =>
                            FocusScope.of(context).requestFocus(_passwordFocus),
                      ),
                      const SizedBox(height: 16),
                      VsTextField(
                        label: 'Password',
                        controller: _password,
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscure,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[AutofillHints.password],
                        validator: _validatePassword,
                        onSubmitted: (_) => _submit(),
                        suffix: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: VsColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        context.showSnack('Password reset coming soon.'),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                VsButton.primary(
                  label: 'Sign in',
                  loading: _submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 14),
                Row(
                  children: const <Widget>[
                    Expanded(child: Divider(color: VsColors.border)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'or',
                        style: TextStyle(color: VsColors.textMuted),
                      ),
                    ),
                    Expanded(child: Divider(color: VsColors.border)),
                  ],
                ),
                const SizedBox(height: 14),
                VsButton.secondary(
                  label: 'Sign in with OTP only',
                  icon: Icons.sms_outlined,
                  onPressed: _submitting
                      ? null
                      : () => context.push(
                            VsRoutes.otp,
                            extra: _identifier.text.trim().isEmpty
                                ? 'your registered number'
                                : _identifier.text.trim(),
                          ),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: VsColors.textSecondary),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => context.showSnack(
                          'Sign-up flow ships in the next sprint.',
                        ),
                        child: const Text('Create one'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
