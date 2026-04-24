import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale/locale_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.translate),
      tooltip: l10n.changeLanguage,
      initialValue: current,
      onSelected: (locale) =>
          ref.read(localeProvider.notifier).setLocale(locale),
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: const Locale('en'),
          checked: current?.languageCode == 'en',
          child: Text(l10n.languageEnglish),
        ),
        CheckedPopupMenuItem(
          value: const Locale('my', 'MM'),
          checked: current?.languageCode == 'my',
          child: Text(l10n.languageMyanmar),
        ),
      ],
    );
  }
}
