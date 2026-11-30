/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/providers/restrictions/wellbeing_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/providers/usage/shorts_screen_time_provider.dart';
import 'package:mindful/ui/common/content_section_header.dart';
import 'package:mindful/config/app_colors.dart';
import 'package:mindful/core/extensions/ext_duration.dart';
import 'package:mindful/core/extensions/ext_int.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/ui/common/scaffold_shell.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/permissions/accessibility_permission_card.dart';
import 'package:mindful/ui/screens/shorts_blocking/shorts_timer_chart.dart';
import 'package:mindful/ui/screens/shorts_blocking/sliver_shorts_quick_actions.dart';

class ShortsBlockingScreen extends ConsumerWidget {
  const ShortsBlockingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortsScreenTimeSec = ref.watch(shortsScreenTimeProvider).value ?? 0;

    final allowedShortContentTimeSec =
        ref.watch(wellBeingProvider.select((v) => v.allowedShortsTimeSec));

    final haveAccessibilityPermission = ref.watch(
      permissionProvider.select((v) => v.haveAccessibilityPermission),
    );

    final remainingTimeSec = allowedShortContentTimeSec.isNegative
        ? 0
        : max(
            0,
            (allowedShortContentTimeSec - shortsScreenTimeSec),
          );

    return ScaffoldShell(
      items: [
        NavbarItem(
          icon: FluentIcons.arrow_flow_diagonal_up_right_12_filled,
          filledIcon: FluentIcons.arrow_flow_diagonal_up_right_12_filled,
          titleText: context.locale.shorts_blocking_tab_title,
          subtitleText: "Hide short-form video",
          sliverBody: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              /// Hero card
              RoundedContainer(
                circularRadius: 24,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(22),
                alignment: Alignment.centerLeft,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.heroGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StyledText("Shorts watched today",
                        fontSize: 13, color: Colors.white),
                    const SizedBox(height: 6),
                    StyledText(
                      Duration(seconds: shortsScreenTimeSec).toTimeFull(context),
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ],
                ),
              ).sliver,

              const AccessibilityPermissionCard(),

              /// Quick actions
              SliverShortsQuickActions(
                haveNecessaryPerms: haveAccessibilityPermission,
              ),

              const SliverTabsBottomPadding(),
            ],
          ),
        )
      ],
    );
  }
}
