import 'package:appflowy/shared/fallback_localizations_delegate.dart';
import 'package:appflowy/util/locale_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  const supportedLocales = [
    Locale('en', 'US'),
    Locale('en', 'GB'),
    Locale('fr', 'FR'),
    Locale('fr', 'CA'),
    Locale('kab'),
  ];

  group('LocaleSupportExtension', () {
    test('normalizes empty country code to null', () {
      const savedKabyle = Locale('kab', '');
      expect(savedKabyle.normalizeEmptyCountryCode(), const Locale('kab'));
      expect(
        const Locale('en', 'US').normalizeEmptyCountryCode(),
        const Locale('en', 'US'),
      );
    });

    test('resolves saved empty-country and regional Kabyle locales', () {
      expect(
        const Locale('kab', '').resolveSupportedLocale(supportedLocales),
        const Locale('kab'),
      );
      expect(
        const Locale('kab', 'DZ').resolveSupportedLocale(supportedLocales),
        const Locale('kab'),
      );
      expect(
        const Locale('kab').resolveSupportedLocale(supportedLocales),
        const Locale('kab'),
      );
    });

    test('preserves exact regional matches and falls back cleanly', () {
      expect(
        const Locale('fr', 'CA').resolveSupportedLocale(supportedLocales),
        const Locale('fr', 'CA'),
      );
      expect(
        const Locale('fr', 'BE').resolveSupportedLocale(supportedLocales),
        const Locale('fr', 'FR'),
      );
      expect(
        const Locale('xx', 'YY').resolveSupportedLocale(supportedLocales),
        const Locale('en', 'US'),
      );
    });

    test('falls back safely for DateFormat when intl lacks locale data',
        () async {
      await initializeDateFormatting('en_US');
      final safeKab = const Locale('kab').toSafeDateFormatLocale();
      expect(safeKab, 'en_US');
      expect(
        DateFormat.yMMMMd(safeKab).format(DateTime(2026, 12, 31)),
        isNotEmpty,
      );
    });
  });

  group('Fallback localizations delegates', () {
    test('only intercept kab locale and load default localizations', () async {
      const materialDelegate = FallbackMaterialLocalizationsDelegate();
      const cupertinoDelegate = FallbackCupertinoLocalizationsDelegate();
      const widgetsDelegate = FallbackWidgetsLocalizationsDelegate();

      expect(materialDelegate.isSupported(const Locale('kab')), isTrue);
      expect(materialDelegate.isSupported(const Locale('kab', 'DZ')), isTrue);
      expect(materialDelegate.isSupported(const Locale('en', 'US')), isFalse);

      expect(cupertinoDelegate.isSupported(const Locale('kab')), isTrue);
      expect(cupertinoDelegate.isSupported(const Locale('fr', 'FR')), isFalse);

      expect(widgetsDelegate.isSupported(const Locale('kab')), isTrue);
      expect(widgetsDelegate.isSupported(const Locale('fr', 'FR')), isFalse);

      expect(await materialDelegate.load(const Locale('kab')), isNotNull);
      expect(await cupertinoDelegate.load(const Locale('kab')), isNotNull);
      expect(await widgetsDelegate.load(const Locale('kab')), isNotNull);
    });
  });
}
