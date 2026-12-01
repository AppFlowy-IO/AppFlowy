import 'package:appflowy/core/helpers/url_launcher.dart';
import 'package:appflowy/generated/locale_keys.g.dart';
import 'package:appflowy/shared/version_checker/version_checker.dart';
import 'package:appflowy/startup/tasks/app_widget.dart';
import 'package:appflowy/startup/tasks/device_info_task.dart';
import 'package:appflowy/workspace/presentation/home/menu/sidebar/space/shared_widget.dart';
import 'package:appflowy/workspace/presentation/widgets/dialogs.dart';
import 'package:appflowy_backend/log.dart';
import 'package:appflowy_ui/appflowy_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flowy_infra_ui/flowy_infra_ui.dart';
import 'package:flutter/material.dart';
import 'package:universal_platform/universal_platform.dart';

class SettingsAppVersion extends StatelessWidget {
  const SettingsAppVersion({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Rebuild when the latest version changes, e.g. after the user manually
    // checks for updates.
    return ValueListenableBuilder<String>(
      valueListenable: ApplicationInfo.latestVersionNotifier,
      builder: (context, _, __) => ApplicationInfo.isUpdateAvailable
          ? const _UpdateAppSection()
          : _buildIsUpToDate(context),
    );
  }

  Widget _buildIsUpToDate(BuildContext context) {
    final theme = AppFlowyTheme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.settings_accountPage_isUpToDate.tr(),
                style: theme.textStyle.body.enhanced(
                  color: theme.textColorScheme.primary,
                ),
              ),
              VSpace(theme.spacing.s),
              Text(
                LocaleKeys.settings_accountPage_officialVersion.tr(
                  namedArgs: {
                    'version': ApplicationInfo.applicationVersion,
                  },
                ),
                style: theme.textStyle.caption.standard(
                  color: theme.textColorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
        // The update feed is only set up on desktop platforms.
        if (!UniversalPlatform.isMobile) const _CheckForUpdatesButton(),
      ],
    );
  }
}

/// Lets the user manually check whether a newer version is available.
class _CheckForUpdatesButton extends StatefulWidget {
  const _CheckForUpdatesButton();

  @override
  State<_CheckForUpdatesButton> createState() => _CheckForUpdatesButtonState();
}

class _CheckForUpdatesButtonState extends State<_CheckForUpdatesButton> {
  bool _isChecking = false;

  @override
  Widget build(BuildContext context) {
    return OutlinedRoundedButton(
      text: _isChecking
          ? LocaleKeys.autoUpdate_checkingForUpdates.tr()
          : LocaleKeys.autoUpdate_checkForUpdates.tr(),
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      onTap: _isChecking ? null : _checkForUpdates,
    );
  }

  Future<void> _checkForUpdates() async {
    setState(() => _isChecking = true);
    Log.info('[AutoUpdater] Manually checking for updates');

    final success = await versionChecker.refreshLatestVersion();

    // Refreshing the version may rebuild the parent and dispose this widget
    // (the "up to date" section is replaced by the "update available" one),
    // so don't rely on this widget being mounted from here on.
    if (mounted) {
      setState(() => _isChecking = false);
    }

    if (!success) {
      showToastNotification(
        message: LocaleKeys.autoUpdate_checkForUpdatesFailed.tr(),
        type: ToastificationType.error,
      );
      return;
    }

    if (!ApplicationInfo.isUpdateAvailable) {
      showToastNotification(
        message: LocaleKeys.autoUpdate_upToDateMessage.tr(),
      );
      return;
    }

    // A critical update is already handled by the mandatory, non-dismissible
    // dialog shown by AutoUpdateTask, don't stack another prompt on top of it.
    if (ApplicationInfo.isCriticalUpdate) {
      return;
    }

    final dialogContext = AppGlobals.rootNavKey.currentContext;
    if (dialogContext == null || !dialogContext.mounted) {
      return;
    }

    await showCustomConfirmDialog(
      context: dialogContext,
      title: LocaleKeys.autoUpdate_updateAvailableTitle.tr(),
      description: LocaleKeys.autoUpdate_updateAvailableDescription.tr(
        namedArgs: {
          'currentVersion': ApplicationInfo.applicationVersion,
          'newVersion': ApplicationInfo.latestVersion,
        },
      ),
      builder: (_) => const SizedBox.shrink(),
      style: ConfirmPopupStyle.cancelAndOk,
      confirmLabel: LocaleKeys.autoUpdate_settingsUpdateButton.tr(),
      onConfirm: () {
        versionChecker.checkForUpdate();
      },
    );
  }
}

class _UpdateAppSection extends StatelessWidget {
  const _UpdateAppSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildDescription(context)),
        _buildUpdateButton(),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return PrimaryRoundedButton(
      text: LocaleKeys.autoUpdate_settingsUpdateButton.tr(),
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      fontWeight: FontWeight.w500,
      radius: 8.0,
      onTap: () {
        Log.info('[AutoUpdater] Checking for updates');
        versionChecker.checkForUpdate();
      },
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildRedDot(),
            const HSpace(6),
            Flexible(
              child: FlowyText.medium(
                LocaleKeys.autoUpdate_settingsUpdateTitle.tr(
                  namedArgs: {
                    'newVersion': ApplicationInfo.latestVersion,
                  },
                ),
                figmaLineHeight: 17,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const VSpace(4),
        _buildCurrentVersionAndLatestVersion(context),
      ],
    );
  }

  Widget _buildCurrentVersionAndLatestVersion(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Opacity(
            opacity: 0.7,
            child: FlowyText.regular(
              LocaleKeys.autoUpdate_settingsUpdateDescription.tr(
                namedArgs: {
                  'currentVersion': ApplicationInfo.applicationVersion,
                  'newVersion': ApplicationInfo.latestVersion,
                },
              ),
              fontSize: 12,
              figmaLineHeight: 13,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const HSpace(6),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              afLaunchUrlString('https://www.appflowy.io/what-is-new');
            },
            child: FlowyText.regular(
              LocaleKeys.autoUpdate_settingsUpdateWhatsNew.tr(),
              decoration: TextDecoration.underline,
              color: Theme.of(context).colorScheme.primary,
              fontSize: 12,
              figmaLineHeight: 13,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRedDot() {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFFFB006D),
        shape: BoxShape.circle,
      ),
    );
  }
}
