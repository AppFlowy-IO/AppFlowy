import 'dart:convert';
import 'dart:io';

import 'package:appflowy/workspace/application/settings/appearance/desktop_appearance.dart';
import 'package:flowy_infra/colorscheme/colorscheme.dart';
import 'package:flowy_infra/plugins/service/location_service.dart';
import 'package:flowy_infra/plugins/service/models/flowy_dynamic_plugin.dart';
import 'package:flowy_infra/plugins/service/plugin_service.dart';
import 'package:flowy_infra/theme.dart';
import 'package:flowy_infra/utils/color_converter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MockPluginService implements FlowyPluginService {
  MockPluginService({Iterable<FlowyDynamicPlugin> plugins = const []})
      : _plugins = plugins;

  final Iterable<FlowyDynamicPlugin> _plugins;

  @override
  Future<void> addPlugin(FlowyDynamicPlugin plugin) =>
      throw UnimplementedError();

  @override
  Future<FlowyDynamicPlugin?> lookup({required String name}) =>
      throw UnimplementedError();

  @override
  Future<DynamicPluginLibrary> get plugins async => _plugins;

  @override
  void setLocation(PluginLocationService locationService) =>
      throw UnimplementedError();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  group('AppTheme', () {
    test('fallback theme', () {
      const theme = AppTheme.fallback;

      expect(theme.builtIn, true);
      expect(theme.themeName, BuiltInTheme.defaultTheme);
      expect(theme.lightTheme, isA<FlowyColorScheme>());
      expect(theme.darkTheme, isA<FlowyColorScheme>());
    });

    test('built-in themes', () {
      final themes = AppTheme.builtins;

      expect(themes, isNotEmpty);
      for (final theme in themes) {
        expect(theme.builtIn, true);
        expect(
          theme.themeName,
          anyOf([
            BuiltInTheme.defaultTheme,
            BuiltInTheme.dandelion,
            BuiltInTheme.lavender,
            BuiltInTheme.lemonade,
          ]),
        );
        expect(theme.lightTheme, isA<FlowyColorScheme>());
        expect(theme.darkTheme, isA<FlowyColorScheme>());
      }
    });

    test('custom theme plugin colors reach desktop themes', () async {
      final tempDirectory =
          await Directory.systemTemp.createTemp('appflowy-theme-test-');
      final pluginDirectory = Directory(
        '${tempDirectory.path}${Platform.pathSeparator}Custom.flowy_plugin',
      )..createSync();

      try {
        await File(
          '${pluginDirectory.path}${Platform.pathSeparator}Custom.light.json',
        ).writeAsString(
          jsonEncode({
            'sidebarBg': '0xffeeeeee',
            'text': '0xff111111',
            'icon': '0xff111111',
            'divider': '0xff333333',
          }),
        );
        await File(
          '${pluginDirectory.path}${Platform.pathSeparator}Custom.dark.json',
        ).writeAsString(
          jsonEncode({
            'sidebarBg': '0xff000000',
            'text': '0xffffffff',
            'icon': '0xffffffff',
            'divider': '0xff333333',
          }),
        );

        final plugin = await FlowyDynamicPlugin.decode(src: pluginDirectory);
        final customTheme = await AppTheme.fromName(
          'Custom',
          pluginService: MockPluginService(plugins: [plugin]),
        );
        final appearance = DesktopAppearance();

        final darkThemeData = appearance.getThemeData(
          customTheme,
          Brightness.dark,
          '',
          'monospace',
        );
        expect(customTheme.darkTheme.sidebarBg, const Color(0xFF000000));
        expect(
          darkThemeData.colorScheme.surfaceContainerHighest,
          const Color(0xFF000000),
        );
        expect(darkThemeData.textTheme.bodyMedium?.color, Colors.white);
        expect(darkThemeData.colorScheme.tertiary, Colors.white);
        expect(darkThemeData.iconTheme.color, Colors.white);
        expect(darkThemeData.dividerColor, const Color(0xFF333333));

        final lightThemeData = appearance.getThemeData(
          customTheme,
          Brightness.light,
          '',
          'monospace',
        );
        expect(
          lightThemeData.colorScheme.surfaceContainerHighest,
          const Color(0xFFEEEEEE),
        );

        final builtInDarkTheme = AppTheme.builtins.first;
        final builtInDarkThemeData = appearance.getThemeData(
          builtInDarkTheme,
          Brightness.dark,
          '',
          'monospace',
        );
        expect(
          builtInDarkThemeData.colorScheme.surfaceContainerHighest,
          builtInDarkTheme.darkTheme.sidebarBg,
        );
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('decimal color strings remain supported', () {
      expect(
        const ColorConverter().fromJson('4278190080'),
        const Color(0xFF000000),
      );
    });

    test('fromName returns existing theme', () async {
      final theme = await AppTheme.fromName(
        BuiltInTheme.defaultTheme,
        pluginService: MockPluginService(),
      );

      expect(theme, isNotNull);
      expect(theme.builtIn, true);
      expect(theme.themeName, BuiltInTheme.defaultTheme);
      expect(theme.lightTheme, isA<FlowyColorScheme>());
      expect(theme.darkTheme, isA<FlowyColorScheme>());
    });

    test('fromName throws error for non-existent theme', () async {
      expect(
        () async => AppTheme.fromName(
          'bogus',
          pluginService: MockPluginService(),
        ),
        throwsArgumentError,
      );
    });
  });
}
