import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/language_switcher.dart';
import '../../domain/providers/auth_provider.dart';

enum _RegisterMethod { phone, email }

enum _PhoneStage { enterDetails, enterOtp }

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _detailsFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _emailFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _RegisterMethod _method = _RegisterMethod.phone;
  _PhoneStage _phoneStage = _PhoneStage.enterDetails;
  String _verifyingPhone = '';
  String _verifyingName = '';
  bool _loading = false;

  Timer? _resendTimer;
  int _resendSecondsRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _emailNameController.dispose();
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
    if (!_detailsFormKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(phone, name: name);
      if (!mounted) return;
      setState(() {
        _phoneStage = _PhoneStage.enterOtp;
        _verifyingPhone = phone;
        _verifyingName = name;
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
            name: _verifyingName,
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
      await ref
          .read(authRepositoryProvider)
          .sendPhoneOtp(_verifyingPhone, name: _verifyingName);
      if (!mounted) return;
      _startResendTimer();
    } on AppException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signUpWithEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final response = await ref
          .read(authRepositoryProvider)
          .signUpWithPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            name: _emailNameController.text.trim(),
          );
      if (!mounted) return;
      if (response.session != null) {
        _onAuthSuccess();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).authCheckEmailToConfirm),
          ),
        );
        context.go('/auth/login');
      }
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
        title: Text(_method == _RegisterMethod.phone
            ? l10n.authPhoneSignUpTitle
            : l10n.authEmailSignUpTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              if (_method == _RegisterMethod.phone) ..._phoneSection(l10n),
              if (_method == _RegisterMethod.email) ..._emailSection(l10n),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.authHasAccountPrompt),
                  TextButton(
                    onPressed:
                        _loading ? null : () => context.go('/auth/login'),
                    child: Text(l10n.authSignIn),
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
    if (_phoneStage == _PhoneStage.enterDetails) {
      return [
        Form(
          key: _detailsFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.authName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.authNameRequired
                    : null,
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _loading
                    ? null
                    : () => setState(() {
                          _method = _RegisterMethod.email;
                        }),
                icon: const Icon(Icons.email_outlined, size: 18),
                label: Text(l10n.authUseEmailInstead),
              ),
            ],
          ),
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
                  : Text(l10n.authVerifyAndCreate),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _loading
                      ? null
                      : () => setState(() {
                            _phoneStage = _PhoneStage.enterDetails;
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
              controller: _emailNameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.authName),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.authNameRequired
                  : null,
            ),
            const SizedBox(height: 16),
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
              validator: (v) {
                if (v == null || v.isEmpty) return l10n.authPasswordRequired;
                if (v.length < 8) return l10n.authPasswordMinLength;
                return null;
              },
              onFieldSubmitted: (_) => _signUpWithEmail(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _signUpWithEmail,
              child: _loading
                  ? const _SmallSpinner()
                  : Text(l10n.authSignUp),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _loading
                  ? null
                  : () => setState(() {
                        _method = _RegisterMethod.phone;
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
