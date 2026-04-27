import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/language_switcher.dart';
import '../../domain/providers/auth_provider.dart';

enum _LoginMethod { phone, email }

enum _PhoneStage { enterPhone, enterOtp }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _LoginMethod _method = _LoginMethod.phone;
  _PhoneStage _phoneStage = _PhoneStage.enterPhone;
  String _verifyingPhone = '';
  bool _loading = false;
  bool _showMoreOptions = false;

  Timer? _resendTimer;
  int _resendSecondsRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsRemaining = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsRemaining <= 1) {
        timer.cancel();
        setState(() => _resendSecondsRemaining = 0);
      } else {
        setState(() => _resendSecondsRemaining -= 1);
      }
    });
  }

  Future<void> _sendOtp() async {
    if (!_phoneFormKey.currentState!.validate()) return;
    final phone = _phoneController.text.trim();
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(phone);
      if (!mounted) return;
      setState(() {
        _phoneStage = _PhoneStage.enterOtp;
        _verifyingPhone = phone;
        _otpController.clear();
      });
      _startResendTimer();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (!_otpFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneOtp(
            phone: _verifyingPhone,
            token: _otpController.text.trim(),
          );
      if (!mounted) return;
      _onAuthSuccess();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendOtp() async {
    if (_resendSecondsRemaining > 0) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(_verifyingPhone);
      if (!mounted) return;
      _startResendTimer();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      _onAuthSuccess();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithFacebook() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithFacebook();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _onAuthSuccess() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_method == _LoginMethod.phone
            ? l10n.authPhoneSignInTitle
            : l10n.authEmailSignInTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              if (_method == _LoginMethod.phone) ..._phoneSection(l10n),
              if (_method == _LoginMethod.email) ..._emailSection(l10n),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.authNoAccountPrompt),
                  TextButton(
                    onPressed:
                        _loading ? null : () => context.push('/auth/register'),
                    child: Text(l10n.authSignUp),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _phoneSection(AppLocalizations l10n) {
    if (_phoneStage == _PhoneStage.enterPhone) {
      return [
        Form(
          key: _phoneFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.authPhoneNumber,
                  hintText: '+959123456789',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                ],
                validator: (v) => _validatePhone(v, l10n),
                onFieldSubmitted: (_) => _sendOtp(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _sendOtp,
                child: _loading
                    ? const _SmallSpinner()
                    : Text(l10n.authSendOtp),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _MoreOptionsSection(
          expanded: _showMoreOptions,
          onToggle: () => setState(() => _showMoreOptions = !_showMoreOptions),
          onUseEmail: () => setState(() {
            _method = _LoginMethod.email;
            _showMoreOptions = false;
          }),
          onGoogle: _loading ? null : _signInWithGoogle,
          onFacebook: _loading ? null : _signInWithFacebook,
          l10n: l10n,
        ),
      ];
    }
    return [
      Text(
        l10n.authOtpSentTo(_verifyingPhone),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 16),
      Form(
        key: _otpFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: l10n.authOtpCode,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => _validateOtp(v, l10n),
              onFieldSubmitted: (_) => _verifyOtp(),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _loading ? null : _verifyOtp,
              child: _loading
                  ? const _SmallSpinner()
                  : Text(l10n.authVerifyAndSignIn),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _loading
                      ? null
                      : () => setState(() {
                            _phoneStage = _PhoneStage.enterPhone;
                            _otpController.clear();
                            _resendTimer?.cancel();
                            _resendSecondsRemaining = 0;
                          }),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.authChangePhone),
                ),
                TextButton(
                  onPressed: _loading || _resendSecondsRemaining > 0
                      ? null
                      : _resendOtp,
                  child: Text(
                    _resendSecondsRemaining > 0
                        ? l10n.authResendOtpIn(_resendSecondsRemaining)
                        : l10n.authResendOtp,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _emailSection(AppLocalizations l10n) {
    return [
      Form(
        key: _emailFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.authEmail),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.authEmailRequired
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.authPassword),
              validator: (v) => (v == null || v.isEmpty)
                  ? l10n.authPasswordRequired
                  : null,
              onFieldSubmitted: (_) => _signInWithEmail(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading
                    ? null
                    : () => context.push('/auth/forgot-password'),
                child: Text(l10n.authForgotPassword),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _loading ? null : _signInWithEmail,
              child: _loading
                  ? const _SmallSpinner()
                  : Text(l10n.authSignIn),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _loading
                  ? null
                  : () => setState(() {
                        _method = _LoginMethod.phone;
                      }),
              icon: const Icon(Icons.phone_iphone_outlined, size: 18),
              label: Text(l10n.authUsePhoneInstead),
            ),
          ],
        ),
      ),
    ];
  }

  String? _validatePhone(String? value, AppLocalizations l10n) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.authPhoneRequired;
    final regex = RegExp(r'^\+[1-9]\d{7,14}$');
    if (!regex.hasMatch(v)) return l10n.authPhoneInvalid;
    return null;
  }

  String? _validateOtp(String? value, AppLocalizations l10n) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.authOtpRequired;
    if (v.length != 6) return l10n.authOtpInvalid;
    return null;
  }
}

class _MoreOptionsSection extends StatelessWidget {
  const _MoreOptionsSection({
    required this.expanded,
    required this.onToggle,
    required this.onUseEmail,
    required this.onGoogle,
    required this.onFacebook,
    required this.l10n,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onUseEmail;
  final VoidCallback? onGoogle;
  final VoidCallback? onFacebook;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          onPressed: onToggle,
          icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          label: Text(l10n.authMoreOptions),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: !expanded
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onUseEmail,
                      icon: const Icon(Icons.email_outlined),
                      label: Text(l10n.authContinueWithEmail),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onGoogle,
                      icon: const Icon(Icons.g_mobiledata),
                      label: Text(l10n.authContinueWithGoogle),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onFacebook,
                      icon: const Icon(Icons.facebook),
                      label: Text(l10n.authContinueWithFacebook),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SmallSpinner extends StatelessWidget {
  const _SmallSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
