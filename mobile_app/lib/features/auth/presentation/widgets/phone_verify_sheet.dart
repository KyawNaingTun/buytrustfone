import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/providers/auth_provider.dart';

/// Returns true if the current user already has a verified phone number on
/// `auth.users.phone`. If not, opens [showPhoneVerifySheet] and returns the
/// verification result. Caller must ensure the user is signed in first.
Future<bool> ensurePhoneVerified(
  BuildContext context, {
  required String reason,
}) async {
  final phone = Supabase.instance.client.auth.currentUser?.phone;
  if (phone != null && phone.isNotEmpty) return true;
  if (!context.mounted) return false;
  return await showPhoneVerifySheet(context, reason: reason) ?? false;
}

Future<bool?> showPhoneVerifySheet(
  BuildContext context, {
  required String reason,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => _PhoneVerifySheet(reason: reason),
  );
}

enum _Stage { enterPhone, enterOtp }

class _PhoneVerifySheet extends ConsumerStatefulWidget {
  const _PhoneVerifySheet({required this.reason});

  final String reason;

  @override
  ConsumerState<_PhoneVerifySheet> createState() => _PhoneVerifySheetState();
}

class _PhoneVerifySheetState extends ConsumerState<_PhoneVerifySheet> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  _Stage _stage = _Stage.enterPhone;
  String _verifyingPhone = '';
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_phoneFormKey.currentState!.validate()) return;
    final phone = _phoneController.text.trim();
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).requestPhoneChangeOtp(phone);
      if (!mounted) return;
      setState(() {
        _stage = _Stage.enterOtp;
        _verifyingPhone = phone;
        _loading = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack(e.message);
    }
  }

  Future<void> _verifyOtp() async {
    if (!_otpFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneChangeOtp(
            phone: _verifyingPhone,
            token: _otpController.text.trim(),
          );
      if (!mounted) return;
      _snack(AppLocalizations.of(context).phoneVerifyDone);
      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack(e.message);
    }
  }

  void _snack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.verified_user_outlined,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.phoneVerifyTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.reason,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (_stage == _Stage.enterPhone)
            _buildPhoneStage(l10n)
          else
            _buildOtpStage(l10n),
        ],
      ),
    );
  }

  Widget _buildPhoneStage(AppLocalizations l10n) {
    return Form(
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
    );
  }

  Widget _buildOtpStage(AppLocalizations l10n) {
    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.authOtpSentTo(_verifyingPhone),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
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
                : Text(l10n.authVerify),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _loading
                  ? null
                  : () => setState(() {
                        _stage = _Stage.enterPhone;
                        _otpController.clear();
                      }),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.phoneVerifyChange),
            ),
          ),
        ],
      ),
    );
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
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
