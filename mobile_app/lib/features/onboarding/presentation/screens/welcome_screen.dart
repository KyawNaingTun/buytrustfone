import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/web_view_sheet.dart';
import '../../domain/welcome_seen_provider.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Future<void> dismissTo(String route) async {
      await ref.read(welcomeSeenProvider.notifier).markSeen();
      if (!context.mounted) return;
      context.go(route);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              const Expanded(child: _FeatureCarousel()),
              const SizedBox(height: 32),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => dismissTo('/auth/login'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Text(
                        l10n.authSignIn,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => dismissTo('/auth/register'),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Text(
                        l10n.authCreateAccount,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => dismissTo('/home'),
                child: Text(l10n.welcomeContinueAsGuest),
              ),
              const SizedBox(height: 8),
              _TermsFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCarousel extends StatefulWidget {
  const _FeatureCarousel();

  @override
  State<_FeatureCarousel> createState() => _FeatureCarouselState();
}

class _FeatureCarouselState extends State<_FeatureCarousel> {
  static const _autoPlayInterval = Duration(seconds: 4);

  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTimer());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoPlayInterval, (_) => _advance());
  }

  void _advance() {
    if (!_controller.hasClients || !mounted) return;
    final slides = _slidesFor(AppLocalizations.of(context));
    final next = (_index + 1) % slides.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  List<_SlideData> _slidesFor(AppLocalizations l10n) => [
    _SlideData(
      asset: 'assets/walkthrough/welcome.svg',
      title: l10n.welcomeTitle,
      body: l10n.welcomeSubtitle,
    ),
    _SlideData(
      asset: 'assets/walkthrough/certificate.svg',
      title: l10n.welcomeSlide2Title,
      body: l10n.welcomeSlide2Subtitle,
    ),
    _SlideData(
      asset: 'assets/walkthrough/chating.svg',
      title: l10n.welcomeSlide3Title,
      body: l10n.welcomeSlide3Subtitle,
    ),
    _SlideData(
      asset: 'assets/walkthrough/search.svg',
      title: l10n.welcomeSlide4Title,
      body: l10n.welcomeSlide4Subtitle,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = _slidesFor(l10n);
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: slides.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              // Reset the timer so a manual swipe gives the user a full
              // interval before the next auto-advance.
              _startTimer();
            },
            itemBuilder: (_, i) => _SlideView(slide: slides[i]),
          ),
        ),
        const SizedBox(height: 16),
        _Dots(count: slides.length, current: _index),
      ],
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.asset,
    required this.title,
    required this.body,
  });

  final String asset;
  final String title;
  final String body;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SizedBox(
              width: 200,
              child: SvgPicture.asset(
                slide.asset,
                fit: BoxFit.contain,
                semanticsLabel: slide.title,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          slide.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          slide.body,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: i == current
                  ? theme.colorScheme.primary
                  : theme.colorScheme.primary.withValues(alpha: 0.25),
            ),
          ),
      ],
    );
  }
}

class _TermsFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final base = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final link = base?.copyWith(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );

    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        style: base,
        children: [
          TextSpan(text: '${l10n.welcomeTermsAgreement} '),
          TextSpan(
            text: l10n.welcomeTermsLink,
            style: link,
            recognizer: TapGestureRecognizer()
              ..onTap = () => showWebViewSheet(
                context,
                url: AppConstants.termsOfServiceUrl,
                title: l10n.welcomeTermsLink,
              ),
          ),
          TextSpan(text: ' ${l10n.welcomeAnd} '),
          TextSpan(
            text: l10n.welcomePrivacyLink,
            style: link,
            recognizer: TapGestureRecognizer()
              ..onTap = () => showWebViewSheet(
                context,
                url: AppConstants.privacyPolicyUrl,
                title: l10n.welcomePrivacyLink,
              ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
