import 'package:appflowy/shared/version_checker/version_checker.dart';
import 'package:appflowy/startup/tasks/device_info_task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VersionChecker.refreshLatestVersion', () {
    setUp(() {
      ApplicationInfo.applicationVersion = '0.11.4';
      ApplicationInfo.latestVersionNotifier.value = '0.11.5';
    });

    test('returns false and keeps the known version if no feed url is set',
        () async {
      final result = await VersionChecker().refreshLatestVersion();

      expect(result, isFalse);
      // a failed refresh must not erase the previously known latest version
      expect(ApplicationInfo.latestVersion, '0.11.5');
      expect(ApplicationInfo.isUpdateAvailable, isTrue);
    });
  });

  group('ApplicationInfo.isUpdateAvailable', () {
    setUp(() {
      ApplicationInfo.applicationVersion = '0.11.4';
    });

    test('is true only when the latest version is newer', () {
      ApplicationInfo.latestVersionNotifier.value = '0.11.5';
      expect(ApplicationInfo.isUpdateAvailable, isTrue);

      ApplicationInfo.latestVersionNotifier.value = '0.11.4';
      expect(ApplicationInfo.isUpdateAvailable, isFalse);

      ApplicationInfo.latestVersionNotifier.value = '0.11.3';
      expect(ApplicationInfo.isUpdateAvailable, isFalse);
    });
  });
}
