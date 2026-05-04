import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/providers/credits_provider.dart';

/// Compact credit balance pill suitable for app bars.
///
/// Tapping the pill takes the user to the wallet screen so they can top up
/// or view transaction history.
class CreditBalanceIndicator extends ConsumerWidget {
  const CreditBalanceIndicator({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(creditWalletProvider);
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap ?? () => context.push('/wallet'),
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.toll_outlined,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 4),
            wallet.when(
              data: (w) => Text(
                w.balance.toString(),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              loading: () => const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
              error: (_, _) => const Text('—'),
            ),
          ],
        ),
      ),
    );
  }
}
