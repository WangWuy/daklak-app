import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/config/l10n.dart';
import '../../core/storage/app_prefs.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('vi')) {
    _load();
  }

  static const _key = 'locale';

  Future<void> _load() async {
    await AppPrefs.instance.init();
    final stored = AppPrefs.instance.getString(_key);
    if (stored != null && AppLocalizations.supportedLocales.any((l) => l.languageCode == stored)) {
      state = Locale(stored);
    }
  }

  Future<void> switchLocale() async {
    final next = state.languageCode == 'vi' ? const Locale('en') : const Locale('vi');
    state = next;
    await AppPrefs.instance.setString(_key, next.languageCode);
  }
}
