import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../data/credits_repository.dart';
import '../../domain/models/credit_package_model.dart';
import '../../domain/models/topup_request_model.dart';
import '../../domain/providers/credits_provider.dart';

/// Visible label for each supported payment method, plus the destination
/// account / agent address shown to the buyer. Tweak the destinations to your
/// real merchant numbers in production.
const _paymentMethods = <_PaymentMethodInfo>[
  _PaymentMethodInfo(
    method: PaymentMethod.kbzpay,
    label: 'KBZPay',
    destination: '09-xxx-xxx-xxx',
    icon: Icons.account_balance_wallet,
  ),
  _PaymentMethodInfo(
    method: PaymentMethod.wavemoney,
    label: 'Wave Money',
    destination: '09-xxx-xxx-xxx',
    icon: Icons.waves,
  ),
  _PaymentMethodInfo(
    method: PaymentMethod.mpt,
    label: 'MPT Money',
    destination: '09-xxx-xxx-xxx',
    icon: Icons.sim_card,
  ),
  _PaymentMethodInfo(
    method: PaymentMethod.mytel,
    label: 'Mytel Pay',
    destination: '09-xxx-xxx-xxx',
    icon: Icons.sim_card,
  ),
  _PaymentMethodInfo(
    method: PaymentMethod.ooredoo,
    label: 'Ooredoo Money',
    destination: '09-xxx-xxx-xxx',
    icon: Icons.sim_card,
  ),
  _PaymentMethodInfo(
    method: PaymentMethod.cash,
    label: 'Cash agent',
    destination: 'See in-app for nearest agent address',
    icon: Icons.storefront,
  ),
];

class _PaymentMethodInfo {
  const _PaymentMethodInfo({
    required this.method,
    required this.label,
    required this.destination,
    required this.icon,
  });

  final PaymentMethod method;
  final String label;
  final String destination;
  final IconData icon;
}

class TopupRequestScreen extends ConsumerStatefulWidget {
  const TopupRequestScreen({super.key, required this.packageId});

  final String packageId;

  @override
  ConsumerState<TopupRequestScreen> createState() =>
      _TopupRequestScreenState();
}

class _TopupRequestScreenState extends ConsumerState<TopupRequestScreen> {
  PaymentMethod _method = PaymentMethod.kbzpay;
  final _refController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  Future<void> _submit(CreditPackageModel pkg) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final repo = ref.read(creditsRepositoryProvider);
    final result = await repo.createTopupRequest(
      packageId: pkg.id,
      paymentMethod: _method,
      paymentRef: _refController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      (_) {
        ref.invalidate(myTopupRequestsProvider);
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Top-up Submitted'),
            content: const Text(
              'Your request is under review. Top-ups are usually approved '
              'within 30 minutes.',
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/wallet');
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final packagesAsync = ref.watch(creditPackagesProvider);
    final priceFormatter = NumberFormat.decimalPattern();

    return Scaffold(
      appBar: AppBar(title: const Text('Top up')),
      body: packagesAsync.when(
        data: (packages) {
          final pkg = packages.where((p) => p.id == widget.packageId).firstOrNull;
          if (pkg == null) {
            return const Center(child: Text('Package not found.'));
          }

          final selected = _paymentMethods.firstWhere(
            (m) => m.method == _method,
            orElse: () => _paymentMethods.first,
          );

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(pkg: pkg, languageCode: lang),
                const SizedBox(height: 24),
                Text(
                  'Choose payment method',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _paymentMethods
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m.label),
                          avatar: Icon(m.icon, size: 18),
                          selected: _method == m.method,
                          onSelected: (_) =>
                              setState(() => _method = m.method),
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
                TextFormField(
                  controller: _refController,
                  decoration: const InputDecoration(
                    labelText: 'Transaction reference',
                    helperText:
                        'From your KBZPay / Wave Money receipt — admins use '
                        'this to verify your payment.',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter the transaction reference.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : () => _submit(pkg),
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit top-up request'),
                ),
                const SizedBox(height: 12),
                Text(
                  'Credits are added to your wallet only after admins verify '
                  'your payment in the app you used (e.g. KBZPay).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('$e'))),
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
    final fmt = NumberFormat.decimalPattern();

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
                  Text(pkg.localizedName(languageCode),
                      style: theme.textTheme.titleMedium),
                  Text(
                    '${fmt.format(pkg.totalCredits)} credits'
                    '${pkg.bonus > 0 ? ' (incl. +${pkg.bonus} bonus)' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${fmt.format(pkg.priceMmk)} MMK',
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
            'Pay ${priceFormatter.format(amountMmk)} MMK to',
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
                tooltip: 'Copy',
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: info.destination));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Copied'),
                      duration: Duration(milliseconds: 800),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Use ${info.label} on your phone, send the exact amount, and paste '
            'the transaction reference below.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
