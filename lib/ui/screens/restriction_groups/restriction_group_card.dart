import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/hero_tags.dart';
import 'package:mindful/core/database/app_database.dart';
import 'package:mindful/core/enums/item_position.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/providers/restrictions/apps_restrictions_provider.dart';
import 'package:mindful/providers/restrictions/restriction_groups_provider.dart';
import 'package:mindful/providers/system/parental_controls_provider.dart';
import 'package:mindful/providers/apps/apps_info_provider.dart';
import 'package:mindful/providers/usage/todays_apps_usage_provider.dart';
import 'package:mindful/ui/common/application_icon.dart';
import 'package:mindful/ui/common/default_slide_to_remove.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/common/time_text_short.dart';
import 'package:mindful/ui/dialogs/confirmation_dialog.dart';
import 'package:mindful/ui/screens/restriction_groups/create_update_group_screen.dart';
import 'package:mindful/ui/transitions/default_hero.dart';
import 'package:skeletonizer/skeletonizer.dart';

class RestrictionGroupCard extends ConsumerWidget {
  const RestrictionGroupCard({
    super.key,
    required this.group,
    this.position,
  });

  final RestrictionGroup group;
  final ItemPosition? position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedAppsInfo = ref
        .watch(appsInfoProvider.select((v) => v.value?.values
            .where((e) => group.distractingApps.contains(e.packageName))))
        ?.toList();
    final installedDistractingApps = groupedAppsInfo?.map((e) => e.packageName);

    final timeSpent = ref.watch(
          todaysAppsUsageProvider.select(
            (v) => v.value?.entries
                .where(
                  (e) => installedDistractingApps?.contains(e.key) ?? false,
                )
                .fold<int>(
                  0,
                  (t, e) => (t + e.value.screenTime),
                ),
          ),
        ) ??
        0;

    double progress = timeSpent <= 0 || group.timerSec <= 0
        ? 0
        : max(0, timeSpent / group.timerSec);

    return DefaultHero(
      tag: HeroTags.removeRestrictionGroupTag(group.id),
      child: DefaultSlideToRemove(
        enabled: true,
        key: Key("restrictionGroup.${group.id}"),
        position: position ?? ItemPosition.none,
        onDismiss: () => _deleteGroup(context, ref),
        child: RoundedContainer(
          borderRadius: BorderRadius.circular(0),
          padding: const EdgeInsets.all(18),
          color: Theme.of(context).colorScheme.surfaceContainer,
          onPressed: () => _goToEditScreen(context, ref),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Group title
                    StyledText(
                      group.groupName,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    4.vBox,

                    /// Names of the grouped apps
                    StyledText(
                      groupedAppsInfo == null
                          ? "..."
                          : groupedAppsInfo.map((e) => e.name).join(", "),
                      fontSize: 13,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              12.hBox,

              /// Daily limit
              if (group.timerSec > 0)
                TimeTextShort(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  timeDuration: group.timerSec.seconds,
                  secondaryFontWeight: FontWeight.w500,
                ),
              6.hBox,
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: timeSpent > 0 && group.timerSec > 0 && progress >= 1
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteGroup(BuildContext context, WidgetRef ref) async {
    final controls = ref.read(parentalControlsProvider);
    final isBetweenWindow =
        ref.read(parentalControlsProvider.notifier).isBetweenInvincibleWindow;

    final canModifyTimer = !(controls.isInvincibleModeOn &&
        controls.includeGroupsTimer &&
        !isBetweenWindow &&
        group.timerSec > 0);

    final canModifyActivePeriod = !(controls.isInvincibleModeOn &&
        controls.includeGroupsActivePeriod &&
        !isBetweenWindow &&
        group.periodDurationInMins > 0);

    /// Return if cannot delete
    if (!canModifyTimer || !canModifyActivePeriod) {
      context.showSnackAlert(
        context.locale.invincible_mode_snack_alert,
      );
      return;
    }

    /// Confirm first
    final confirm = await showConfirmationDialog(
      context: context,
      heroTag: HeroTags.removeRestrictionGroupTag(group.id),
      title: context.locale.remove_restriction_group_dialog_title,
      info:
          context.locale.remove_restriction_group_dialog_info(group.groupName),
      icon: FluentIcons.delete_20_filled,
      positiveLabel: context.locale.dialog_button_remove,
    );

    if (!confirm) return;

    /// update associated apps and remove group
    ref.read(appsRestrictionsProvider.notifier).updateAssociatedGroupId(
          appPackages: group.distractingApps,
          groupId: null,
          removeIds: true,
        );

    /// Remove group
    ref.read(restrictionGroupsProvider.notifier).removeGroup(group: group);
  }

  void _goToEditScreen(BuildContext context, WidgetRef ref) {
    final controls = ref.read(parentalControlsProvider);
    final isBetweenWindow =
        ref.read(parentalControlsProvider.notifier).isBetweenInvincibleWindow;

    final canModifyTimer = !(controls.isInvincibleModeOn &&
        controls.includeGroupsTimer &&
        !isBetweenWindow &&
        group.timerSec > 0);

    final canModifyActivePeriod = !(controls.isInvincibleModeOn &&
        controls.includeGroupsActivePeriod &&
        !isBetweenWindow &&
        group.periodDurationInMins > 0);

    /// Go to screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateUpdateRestrictionGroupScreen(
          group: group,
          canUpdateTimer: canModifyTimer,
          canUpdateActivePeriod: canModifyActivePeriod,
        ),
      ),
    );
  }
}
