import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/web_view_sheet.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../../chat/domain/providers/chat_sound_provider.dart';
import '../../../credits/domain/models/credit_transaction_model.dart';
import '../../../credits/domain/providers/credits_provider.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../../onboarding/domain/welcome_seen_provider.dart';
import '../../../ratings/domain/models/rating_model.dart';
import '../../../ratings/domain/providers/ratings_provider.dart';
import '../../../ratings/presentation/widgets/rating_stars.dart';
import '../../../saved/domain/providers/saved_devices_provider.dart';
import '../../domain/providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _confirmAndLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileLogoutConfirmTitle),
        content: Text(l10n.profileLogoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.profileLogout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loggingOut = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
      await ref.read(welcomeSeenProvider.notifier).reset();
      if (mounted) setState(() => _loggingOut = false);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileLogoutFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final isSignedIn = user != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileMyAccount)),
      body: RefreshIndicator(
        onRefresh: () async {
          if (!isSignedIn) return;
          ref.invalidate(currentUserProfileProvider);
          ref.invalidate(devicesBySellerProvider(user.id));
          ref.invalidate(userRatingsProvider(user.id));
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            if (isSignedIn)
              _AccountHeader(userId: user.id)
            else
              const _GuestHeader(),
            if (isSignedIn) const _CreditBalanceCard(),
            const SizedBox(height: 8),
            _SellingBuyingTabs(userId: user?.id),
            const Divider(height: 1),
            if (isSignedIn) _RatingsPreview(userId: user.id),
            const SizedBox(height: 16),
            _SettingsSection(
              isSignedIn: isSignedIn,
              loggingOut: _loggingOut,
              onLogout: _loggingOut ? null : _confirmAndLogout,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _GuestHeader extends StatelessWidget {
  const _GuestHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(
              Icons.person_outline,
              size: 36,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileGuestTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.profileGuestSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            onPressed: () =>
                showAuthPromptSheet(context, reason: l10n.profileGuestSubtitle),
            child: Text(l10n.authSignIn),
          ),
        ],
      ),
    );
  }
}

class _AccountHeader extends ConsumerWidget {
  const _AccountHeader({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(currentUserProfileProvider);
    final ratingsAsync = ref.watch(userRatingsProvider(userId));

    final summary = ratingsAsync.maybeWhen(
      data: RatingSummary.fromRatings,
      orElse: () => const RatingSummary.empty(),
    );

    return profileAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(err.toString(), style: theme.textTheme.bodySmall),
      ),
      data: (profile) {
        final phoneVerified = profile.isVerified;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => context.push('/profile/edit'),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: _Avatar(
                        url: profile.avatarUrl,
                        name: profile.name,
                      ),
                    ),
                    Positioned(
                      bottom: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.profileViewProfile,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.name?.trim().isNotEmpty == true
                                ? profile.name!
                                : l10n.authName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _VerificationChip(verified: phoneVerified),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        RatingStars(score: summary.average, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          summary.count == 0
                              ? l10n.profileNoRatingsShort
                              : '${summary.average.toStringAsFixed(1)} '
                                    '(${l10n.ratingsCount(summary.count)})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerificationChip extends StatelessWidget {
  const _VerificationChip({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    if (!verified) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.profileVerified,
      child: Icon(Icons.verified, size: 20, color: theme.colorScheme.primary),
    );
  }
}

// ---------------------------------------------------------------------------
// Credit balance hero card
// ---------------------------------------------------------------------------

class _CreditBalanceCard extends ConsumerWidget {
  const _CreditBalanceCard();

  static const _lowBalanceThreshold = 50;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final wallet = ref.watch(creditWalletProvider);
    final txs = ref.watch(creditTransactionsProvider);
    final fmt = NumberFormat.decimalPattern();

    final balance = wallet.maybeWhen(data: (w) => w.balance, orElse: () => 0);
    final isLow = balance < _lowBalanceThreshold;
    final lastTopUp = txs.maybeWhen(
      data: (rows) =>
          rows.firstWhere((t) => t.isCredit, orElse: () => _emptyTx),
      orElse: () => _emptyTx,
    );
    final hasTopUp = lastTopUp.id.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/wallet'),
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top row — brand on the left, balance on the right.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.toll,
                                size: 18,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                            // const SizedBox(width: 10),
                            // Flexible(
                            //   child: Text(
                            //     l10n.profileWalletCardTitle,
                            //     style: theme.textTheme.titleMedium?.copyWith(
                            //       fontWeight: FontWeight.w800,
                            //       color: theme.colorScheme.onPrimaryContainer,
                            //       letterSpacing: 0.2,
                            //     ),
                            //     overflow: TextOverflow.ellipsis,
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            fmt.format(balance),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.creditsUnit,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Bottom row — context on the left, CTA on the right.
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              isLow
                                  ? Icons.warning_amber_rounded
                                  : hasTopUp
                                  ? Icons.calendar_today_outlined
                                  : Icons.bolt_outlined,
                              size: 16,
                              color: isLow
                                  ? Colors.orange.shade800
                                  : theme.colorScheme.onPrimaryContainer
                                        .withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                isLow
                                    ? l10n.profileWalletLowBalance
                                    : hasTopUp
                                    ? l10n.profileWalletLastTopUp(
                                        fmt.format(lastTopUp.amount),
                                        DateFormat.MMMd().format(
                                          lastTopUp.createdAt,
                                        ),
                                      )
                                    : l10n.profileWalletTagline,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer
                                      .withValues(alpha: 0.85),
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => context.push('/wallet/buy'),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            l10n.creditsBuyCredits,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sentinel used to mean "no transaction found yet" without nullable juggling
/// inside `maybeWhen`. Detected via `id.isEmpty`.
final _emptyTx = CreditTransactionModel(
  id: '',
  type: CreditTransactionType.adjustment,
  amount: 0,
  balanceAfter: 0,
  description: '',
  createdAt: DateTime.fromMillisecondsSinceEpoch(0),
);

// ---------------------------------------------------------------------------
// Selling / Buying tabs (always visible)
// ---------------------------------------------------------------------------

class _SellingBuyingTabs extends ConsumerStatefulWidget {
  const _SellingBuyingTabs({required this.userId});

  /// Null when guest — used to render placeholder/empty content per tab.
  final String? userId;

  @override
  ConsumerState<_SellingBuyingTabs> createState() => _SellingBuyingTabsState();
}

class _SellingBuyingTabsState extends ConsumerState<_SellingBuyingTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.profileSelling),
            Tab(text: l10n.profileBuying),
          ],
        ),
        SizedBox(
          height: 110,
          child: TabBarView(
            controller: _tabController,
            children: [
              _SellingTab(userId: widget.userId),
              _BuyingTab(isSignedIn: widget.userId != null),
            ],
          ),
        ),
      ],
    );
  }
}

class _SellingTab extends ConsumerWidget {
  const _SellingTab({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (userId == null) {
      return _GuestSectionPrompt(
        icon: Icons.storefront_outlined,
        iconColor: Colors.deepPurple,
        title: l10n.profileMyListings,
        subtitle: l10n.profileGuestSellingPrompt,
      );
    }
    final async = ref.watch(devicesBySellerProvider(userId!));
    final count = async.maybeWhen(
      data: (devices) => devices.length,
      orElse: () => 0,
    );
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        _SectionRow(
          icon: Icons.storefront_outlined,
          iconColor: Colors.deepPurple,
          title: l10n.profileMyListings,
          subtitle: l10n.profileListingsCount(count),
          onTap: () => context.push('/my-devices'),
        ),
      ],
    );
  }
}

class _BuyingTab extends ConsumerWidget {
  const _BuyingTab({required this.isSignedIn});

  final bool isSignedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (!isSignedIn) {
      return _GuestSectionPrompt(
        icon: Icons.favorite_outline,
        iconColor: Colors.pink,
        title: l10n.profileMyLikes,
        subtitle: l10n.profileGuestBuyingPrompt,
      );
    }
    final saved = ref.watch(savedDevicesProvider);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        _SectionRow(
          icon: Icons.favorite_outline,
          iconColor: Colors.pink,
          title: l10n.profileMyLikes,
          subtitle: l10n.profileLikesCount(saved.length),
          onTap: () => context.go('/saved'),
        ),
      ],
    );
  }
}

class _GuestSectionPrompt extends StatelessWidget {
  const _GuestSectionPrompt({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => showAuthPromptSheet(context, reason: subtitle),
            child: Text(l10n.authSignIn),
          ),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings section — always visible
// ---------------------------------------------------------------------------

class _SettingsSection extends ConsumerWidget {
  const _SettingsSection({
    required this.isSignedIn,
    required this.loggingOut,
    required this.onLogout,
  });

  final bool isSignedIn;
  final bool loggingOut;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _SettingsHeader(label: l10n.profileSectionPreferences),
        if (isSignedIn) ...[
          _SettingsTile(
            icon: Icons.edit_outlined,
            iconColor: Colors.blue,
            title: l10n.profileEditProfile,
            onTap: () => context.push('/profile/edit'),
          ),
          const Divider(height: 1, indent: 72),
          const _WalletTile(),
          const Divider(height: 1, indent: 72),
        ],
        const _LanguageTile(),
        const Divider(height: 1, indent: 72),
        const _ThemeTile(),
        const Divider(height: 1, indent: 72),
        const _ChatSoundsTile(),
        const Divider(height: 1, indent: 72),
        _SettingsTile(
          icon: Icons.privacy_tip_outlined,
          iconColor: Colors.indigo,
          title: l10n.profilePrivacyPolicy,
          onTap: () => showWebViewSheet(
            context,
            url: AppConstants.privacyPolicyUrl,
            title: l10n.profilePrivacyPolicy,
          ),
        ),
        const Divider(height: 1, indent: 72),
        const _AppVersionTile(),
        if (isSignedIn) ...[
          const SizedBox(height: 16),
          _LogoutTile(
            label: l10n.profileLogout,
            loading: loggingOut,
            onTap: onLogout,
          ),
        ],
      ],
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
    );
  }
}

class _WalletTile extends ConsumerWidget {
  const _WalletTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final wallet = ref.watch(creditWalletProvider);
    final balance = wallet.maybeWhen(
      data: (w) => w.balance.toString(),
      orElse: () => '—',
    );
    return _SettingsTile(
      icon: Icons.toll_outlined,
      iconColor: Colors.amber,
      title: l10n.profileWallet,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.profileWalletBalance(balance),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 20),
        ],
      ),
      onTap: () => context.push('/wallet'),
    );
  }
}

class _LanguageTile extends ConsumerWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    return _SettingsTile(
      icon: Icons.translate,
      iconColor: Colors.teal,
      title: l10n.changeLanguage,
      trailing: Text(
        _label(l10n, locale),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.outline,
        ),
      ),
      onTap: () => _showSheet(context, ref, locale),
    );
  }

  String _label(AppLocalizations l10n, Locale? locale) =>
      locale?.languageCode == 'en'
      ? l10n.languageEnglish
      : l10n.languageMyanmar;

  Future<void> _showSheet(
    BuildContext context,
    WidgetRef ref,
    Locale? current,
  ) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in supportedAppLocales)
              ListTile(
                leading: Icon(
                  current?.languageCode == option.languageCode
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: current?.languageCode == option.languageCode
                      ? Theme.of(ctx).colorScheme.primary
                      : Theme.of(ctx).colorScheme.outline,
                ),
                title: Text(_label(l10n, option)),
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(option);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    return _SettingsTile(
      icon: Icons.brightness_6_outlined,
      iconColor: Colors.amber,
      title: l10n.profileTheme,
      trailing: Text(
        _label(l10n, mode),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.outline,
        ),
      ),
      onTap: () => _showSheet(context, ref, mode),
    );
  }

  String _label(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
    ThemeMode.system => l10n.profileThemeSystem,
    ThemeMode.light => l10n.profileThemeLight,
    ThemeMode.dark => l10n.profileThemeDark,
  };

  Future<void> _showSheet(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ThemeMode.values)
              ListTile(
                leading: Icon(
                  current == option
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: current == option
                      ? Theme.of(ctx).colorScheme.primary
                      : Theme.of(ctx).colorScheme.outline,
                ),
                title: Text(_label(l10n, option)),
                onTap: () {
                  ref.read(themeModeProvider.notifier).setMode(option);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ChatSoundsTile extends ConsumerWidget {
  const _ChatSoundsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(chatSoundsEnabledProvider);
    return ListTile(
      onTap: () =>
          ref.read(chatSoundsEnabledProvider.notifier).setEnabled(!enabled),
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: Colors.purple.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.volume_up_outlined,
          color: Colors.purple,
          size: 20,
        ),
      ),
      title: Text(
        l10n.settingsChatSounds,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        l10n.settingsChatSoundsSubtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.outline,
        ),
      ),
      trailing: Switch.adaptive(
        value: enabled,
        onChanged: (value) =>
            ref.read(chatSoundsEnabledProvider.notifier).setEnabled(value),
      ),
    );
  }
}

class _AppVersionTile extends StatefulWidget {
  const _AppVersionTile();

  @override
  State<_AppVersionTile> createState() => _AppVersionTileState();
}

class _AppVersionTileState extends State<_AppVersionTile> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = '${info.version} (${info.buildNumber})');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return _SettingsTile(
      icon: Icons.info_outline,
      iconColor: Colors.blueGrey,
      title: l10n.profileAppVersion,
      trailing: Text(
        _version ?? '—',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.outline,
        ),
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({
    required this.label,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.logout, color: theme.colorScheme.error, size: 20),
      ),
      title: loading
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.error,
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ratings preview (signed-in only)
// ---------------------------------------------------------------------------

class _RatingsPreview extends ConsumerWidget {
  const _RatingsPreview({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(userRatingsProvider(userId));

    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (ratings) {
        if (ratings.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ratingsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (final rating in ratings.take(3))
                _MiniRatingTile(rating: rating),
            ],
          ),
        );
      },
    );
  }
}

class _MiniRatingTile extends StatelessWidget {
  const _MiniRatingTile({required this.rating});

  final RatingModel rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = rating.rater?.name ?? '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: _Avatar(url: rating.rater?.avatarUrl, name: name),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    RatingStars(score: rating.score.toDouble(), size: 12),
                  ],
                ),
                if (rating.comment != null && rating.comment!.isNotEmpty)
                  Text(
                    rating.comment!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatar
// ---------------------------------------------------------------------------

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});

  final String? url;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = (name == null || name!.trim().isEmpty)
        ? '?'
        : name!.trim()[0].toUpperCase();
    if (url == null || url!.isEmpty) {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(child: Text(initial)),
      ),
    );
  }
}
