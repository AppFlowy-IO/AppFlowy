import 'dart:ui';

import 'package:intl/intl.dart';

extension LocaleSupportExtension on Locale {
  /// Returns a [Locale] with an empty [countryCode] normalized to `null`.
  Locale normalizeEmptyCountryCode() {
    if (countryCode != null && countryCode!.isEmpty) {
      return Locale(languageCode);
    }
    return this;
  }

  /// Resolves this locale against [supportedLocales]:
  /// 1. Exact match after normalizing an empty country code to `null`.
  /// 2. Language-only match (e.g. `kab_DZ` -> `Locale('kab')`).
  /// 3. First supported locale with the same `languageCode`.
  /// 4. Fallback to `Locale('en', 'US')`.
  Locale resolveSupportedLocale(List<Locale> supportedLocales) {
    final normalized = normalizeEmptyCountryCode();
    if (supportedLocales.contains(normalized)) {
      return normalized;
    }

    for (final supported in supportedLocales) {
      if (supported.languageCode == normalized.languageCode &&
          (supported.countryCode == null || supported.countryCode!.isEmpty)) {
        return supported;
      }
    }

    for (final supported in supportedLocales) {
      if (supported.languageCode == normalized.languageCode) {
        return supported;
      }
    }

    return const Locale('en', 'US');
  }

  /// Returns a locale tag supported by `package:intl`'s [DateFormat],
  /// falling back to `'en_US'` when the active locale (such as `kab`) has no
  /// bundled date-symbol data in `intl`.
  String toSafeDateFormatLocale() {
    final tag = toLanguageTag();
    if (DateFormat.localeExists(tag)) {
      return tag;
    }
    final underscored = tag.replaceAll('-', '_');
    if (DateFormat.localeExists(underscored)) {
      return underscored;
    }
    if (DateFormat.localeExists(languageCode)) {
      return languageCode;
    }
    return 'en_US';
  }
}
