import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Fallback localization delegates for locales supported by AppFlowy
/// translations (such as Kabyle `kab`) that are not bundled in Flutter's
/// built-in `GlobalMaterialLocalizations` / `GlobalCupertinoLocalizations` /
/// `GlobalWidgetsLocalizations`.
///
/// Register these after `context.localizationDelegates` so Flutter's built-in
/// delegates continue to handle every locale they natively support.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'kab';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en', 'US'));

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'kab';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en', 'US'));

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}

class FallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'kab';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      DefaultWidgetsLocalizations.load(const Locale('en', 'US'));

  @override
  bool shouldReload(FallbackWidgetsLocalizationsDelegate old) => false;
}
