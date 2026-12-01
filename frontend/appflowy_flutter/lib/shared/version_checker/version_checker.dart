import 'package:appflowy/core/helpers/url_launcher.dart';
import 'package:appflowy/startup/tasks/device_info_task.dart';
import 'package:appflowy_backend/log.dart';
import 'package:auto_updater/auto_updater.dart';
import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;
import 'package:universal_platform/universal_platform.dart';
import 'package:xml/xml.dart' as xml;

final versionChecker = VersionChecker();

/// Version checker class to handle update checks using appcast XML feeds
class VersionChecker {
  factory VersionChecker() => _instance;

  VersionChecker._internal();
  String? _feedUrl;

  /// Prevents a stalled connection from blocking the update check forever.
  static const _requestTimeout = Duration(seconds: 10);

  /// Incremented on every [refreshLatestVersion] call, so that an older
  /// response can't overwrite the result of a newer one.
  int _refreshSequence = 0;

  static final VersionChecker _instance = VersionChecker._internal();

  /// Sets the appcast XML feed URL
  void setFeedUrl(String url) {
    _feedUrl = url;

    if (UniversalPlatform.isWindows || UniversalPlatform.isMacOS) {
      autoUpdater.setFeedURL(url);
      // disable the auto update check
      autoUpdater.setScheduledCheckInterval(0);
    }
  }

  /// Checks for updates by fetching and parsing the appcast XML
  /// Returns a list of [AppcastItem] or throws an exception if the feed URL is not set
  Future<AppcastItem?> checkForUpdateInformation() async {
    if (_feedUrl == null) {
      Log.error('Feed URL is not set');
      return null;
    }

    try {
      final response =
          await http.get(Uri.parse(_feedUrl!)).timeout(_requestTimeout);
      if (response.statusCode != 200) {
        Log.info('Failed to fetch appcast XML: ${response.statusCode}');
        return null;
      }

      // Parse XML content
      final document = xml.XmlDocument.parse(response.body);
      final items = document.findAllElements('item');

      // Convert XML items to AppcastItem objects
      return items
          .map(_parseAppcastItem)
          .nonNulls
          .firstWhereOrNull((e) => e.os == ApplicationInfo.os);
    } catch (e) {
      Log.info('Failed to check for updates: $e');
    }

    return null;
  }

  /// Fetches the latest release information and stores it in [ApplicationInfo],
  /// so that [ApplicationInfo.isUpdateAvailable] reflects the newest release.
  ///
  /// Returns `false` if the latest version could not be determined, e.g. when
  /// the feed URL is not set or the network request failed.
  Future<bool> refreshLatestVersion() async {
    final sequence = ++_refreshSequence;
    final item = await checkForUpdateInformation();
    if (item == null) {
      return false;
    }

    // A newer refresh has been started in the meantime, let it win.
    if (sequence != _refreshSequence) {
      return true;
    }

    // Update the version first: setting the appcast item notifies the critical
    // update listener, which reads the latest version to build its dialog.
    ApplicationInfo.latestVersionNotifier.value =
        item.displayVersionString ?? '';
    ApplicationInfo.latestAppcastItem = item;
    return true;
  }

  /// For Windows and macOS, calling this API will trigger the auto updater to check for updates
  /// For Linux, it will open the official website in the browser if there is a new version

  Future<void> checkForUpdate() async {
    if (UniversalPlatform.isLinux) {
      // open the official website in the browser
      await afLaunchUrlString('https://appflowy.com/download');
    } else {
      await autoUpdater.checkForUpdates();
    }
  }

  AppcastItem? _parseAppcastItem(xml.XmlElement item) {
    final enclosure = item.findElements('enclosure').firstOrNull;
    return AppcastItem.fromJson({
      'title': item.findElements('title').firstOrNull?.innerText,
      'versionString': item
          .findElements('sparkle:shortVersionString')
          .firstOrNull
          ?.innerText,
      'displayVersionString': item
          .findElements('sparkle:shortVersionString')
          .firstOrNull
          ?.innerText,
      'releaseNotesUrl':
          item.findElements('releaseNotesLink').firstOrNull?.innerText,
      'pubDate': item.findElements('pubDate').firstOrNull?.innerText,
      'fileURL': enclosure?.getAttribute('url') ?? '',
      'os': enclosure?.getAttribute('sparkle:os') ?? '',
      'criticalUpdate':
          enclosure?.getAttribute('sparkle:criticalUpdate') ?? false,
    });
  }
}
