import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/credits_repository.dart';
import '../../domain/models/credit_package_model.dart';
import '../../domain/models/topup_request_model.dart';
import '../../domain/providers/credits_provider.dart';

/// Visible label for each supported payment method, plus the destination
/// account / agent address shown to the buyer. Tweak the destinations to your
/// real merchant numbers in production.
class _PaymentMethodInfo {
  const _PaymentMethodInfo({
    required this.method,
    required this.label,
    required this.destination,
    required this.icon,
    this.qrAssetPath,
  });

  final PaymentMethod method;
  final String label;
  final String destination;
  final IconData icon;

  /// Path to a bundled merchant-QR PNG (declared in pubspec under
  /// `assets/qr/`). Null means no QR is available for this method.
  final String? qrAssetPath;
}

List<_PaymentMethodInfo> _paymentMethodsFor(AppLocalizations l10n) {
  return [
    _PaymentMethodInfo(
      method: PaymentMethod.kbzpay,
      label: l10n.creditsPaymentMethodKbzpay,
      destination: '09-xxx-xxx-xxx',
      icon: Icons.account_balance_wallet,
      qrAssetPath: 'assets/qr/kbzpay.png',
    ),
    _PaymentMethodInfo(
      method: PaymentMethod.wavemoney,
      label: l10n.creditsPaymentMethodWavemoney,
      destination: '09-xxx-xxx-xxx',
      icon: Icons.waves,
      qrAssetPath: 'assets/qr/wavemoney.png',
    ),
  ];
}

class TopupRequestScreen extends ConsumerStatefulWidget {
  const TopupRequestScreen({super.key, required this.packageId});

  final String packageId;

  @override
  ConsumerState<TopupRequestScreen> createState() => _TopupRequestScreenState();
}

class _TopupRequestScreenState extends ConsumerState<TopupRequestScreen> {
  PaymentMethod _method = PaymentMethod.kbzpay;
  final _refController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  XFile? _screenshot;
  bool _submitting = false;

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 90,
      );
      if (picked == null) return;
      setState(() => _screenshot = picked);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showScreenshotPicker() async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.creditsTopupScreenshotPickGallery),
              onTap: () {
                Navigator.pop(ctx);
                _pickScreenshot(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.creditsTopupScreenshotPickCamera),
              onTap: () {
                Navigator.pop(ctx);
                _pickScreenshot(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(CreditPackageModel pkg) async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context);
    if (_screenshot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.creditsTopupScreenshotRequired)),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.creditsTopupNotSignedIn)));
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(creditsRepositoryProvider);

    final uploadResult = await repo.uploadScreenshot(
      userId: user.id,
      localPath: _screenshot!.path,
    );

    final screenshotUrl = uploadResult.fold((failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      }
      return null;
    }, (url) => url);

    if (!mounted) return;
    if (screenshotUrl == null) {
      setState(() => _submitting = false);
      return;
    }

    final ref0 = _refController.text.trim();
    final result = await repo.createTopupRequest(
      packageId: pkg.id,
      paymentMethod: _method,
      paymentRef: ref0.isEmpty ? null : ref0,
      screenshotUrl: screenshotUrl,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      },
      (_) {
        ref.invalidate(myTopupRequestsProvider);
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.creditsTopupSubmittedTitle),
            content: Text(l10n.creditsTopupSubmittedBody),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/wallet');
                },
                child: Text(l10n.creditsTopupOk),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(langProvider);
    final packagesAsync = ref.watch(creditPackagesProvider);
    final priceFormatter = NumberFormat.decimalPattern();
    final paymentMethods = _paymentMethodsFor(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsTopupTitle)),
      body: packagesAsync.when(
        data: (packages) {
          final pkg = packages
              .where((p) => p.id == widget.packageId)
              .firstOrNull;
          if (pkg == null) {
            return Center(child: Text(l10n.creditsTopupPackageNotFound));
          }

          final selected = paymentMethods.firstWhere(
            (m) => m.method == _method,
            orElse: () => paymentMethods.first,
          );

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(pkg: pkg, languageCode: lang),
                const SizedBox(height: 24),
                Text(
                  l10n.creditsTopupChooseMethod,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: paymentMethods
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m.label),
                          avatar: Icon(m.icon, size: 18),
                          selected: _method == m.method,
                          onSelected: (_) => setState(() => _method = m.method),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                _PaymentInstructionsCard(
                  info: selected,
                  amountMmk: pkg.priceMmk,
                  priceFormatter: priceFormatter,
                ),
                const SizedBox(height: 16),
                _ScreenshotPicker(
                  screenshot: _screenshot,
                  onPick: _showScreenshotPicker,
                  onRemove: () => setState(() => _screenshot = null),
                ),
                // const SizedBox(height: 16),
                // TextFormField(
                //   controller: _refController,
                //   decoration: InputDecoration(
                //     labelText: l10n.creditsTopupRefLabelOptional,
                //     helperText: l10n.creditsTopupRefHelper,
                //     border: const OutlineInputBorder(),
                //   ),
                // ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : () => _submit(pkg),
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.creditsTopupSubmit),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.creditsTopupDisclaimer,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(padding: const EdgeInsets.all(16), child: Text('$e')),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.pkg, required this.languageCode});

  final CreditPackageModel pkg;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final fmt = NumberFormat.decimalPattern();
    final creditsText = pkg.bonus > 0
        ? l10n.creditsTopupSummaryCreditsWithBonus(
            fmt.format(pkg.totalCredits),
            pkg.bonus,
          )
        : l10n.creditsTopupSummaryCredits(fmt.format(pkg.totalCredits));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.toll, size: 36, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkg.localizedName(languageCode),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(creditsText, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              l10n.creditsPriceMmk(fmt.format(pkg.priceMmk)),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentInstructionsCard extends StatelessWidget {
  const _PaymentInstructionsCard({
    required this.info,
    required this.amountMmk,
    required this.priceFormatter,
  });

  final _PaymentMethodInfo info;
  final int amountMmk;
  final NumberFormat priceFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creditsTopupPayInstruction(priceFormatter.format(amountMmk)),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  info.destination,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.creditsTopupCopyTooltip,
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: info.destination));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.creditsTopupCopiedSnack),
                      duration: const Duration(milliseconds: 800),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.creditsTopupMethodHint(info.label),
            style: theme.textTheme.bodySmall,
          ),
          if (info.qrAssetPath != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_2, size: 18),
                label: Text(l10n.creditsTopupShowQr),
                onPressed: () => _showQrDialog(context, info),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showQrDialog(BuildContext context, _PaymentMethodInfo info) {
    showDialog<void>(
      context: context,
      builder: (_) => _QrDialog(info: info),
    );
  }
}

class _QrDialog extends StatelessWidget {
  const _QrDialog({required this.info});

  final _PaymentMethodInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final assetPath = info.qrAssetPath!;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(info.icon, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.creditsTopupQrDialogTitle(info.label),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 320,
                maxHeight: 320,
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Image.asset(
                    assetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          l10n.creditsTopupQrMissing,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(
              info.destination,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.creditsTopupQrHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScreenshotPicker extends StatelessWidget {
  const _ScreenshotPicker({
    required this.screenshot,
    required this.onPick,
    required this.onRemove,
  });

  final XFile? screenshot;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final hasShot = screenshot != null;

    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasShot
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            width: hasShot ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: hasShot
                    ? Image.file(File(screenshot!.path), fit: BoxFit.cover)
                    : Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.receipt_long_outlined),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasShot
                        ? l10n.creditsTopupScreenshotSelected
                        : l10n.creditsTopupScreenshotLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.creditsTopupScreenshotHelper,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (hasShot)
              IconButton(
                tooltip: l10n.creditsTopupScreenshotRemove,
                icon: const Icon(Icons.close),
                onPressed: onRemove,
              )
            else
              const Icon(Icons.upload_outlined),
          ],
        ),
      ),
    );
  }
}
