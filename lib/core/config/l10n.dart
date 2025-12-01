import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(Localizations.localeOf(context));

  static const supportedLocales = [
    Locale('vi'),
    Locale('en'),
  ];

  static const _localizedValues = <String, Map<String, String>>{
    'vi': {
      'home': 'Trang chủ',
      'about': 'Giới thiệu',
      'categories': 'Danh mục',
      'gallery': 'Thư viện',
      'search': 'Tìm kiếm',
      'toggle_theme': 'Đổi giao diện',
      'toggle_locale': 'Đổi ngôn ngữ',
    },
    'en': {
      'home': 'Home',
      'about': 'About',
      'categories': 'Categories',
      'gallery': 'Gallery',
      'search': 'Search',
      'toggle_theme': 'Toggle theme',
      'toggle_locale': 'Switch language',
    },
  };

  String t(String key) {
    final langMap = _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return langMap[key] ?? key;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
