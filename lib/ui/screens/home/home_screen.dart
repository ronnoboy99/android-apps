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
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/config/hero_tags.dart';
import 'package:mindful/providers/system/mindful_settings_provider.dart';
import 'package:mindful/ui/common/scaffold_shell.dart';
import 'package:mindful/ui/dialogs/confirmation_dialog.dart';
import 'package:mindful/ui/screens/home/bedtime/tab_bedtime.dart';
import 'package:mindful/ui/screens/home/bedtime/bedtime_toggle_button.dart';
import 'package:mindful/ui/screens/home/blocking/tab_blocking.dart';
import 'package:mindful/ui/screens/home/dashboard/customize_glance_cards.dart';
import 'package:mindful/ui/screens/home/dashboard/focus_now_fab.dart';
import 'package:mindful/ui/screens/home/dashboard/greetings_username.dart';
import 'package:mindful/ui/screens/home/dashboard/tab_dashboard.dart';
import 'package:mindful/ui/screens/home/notifications/new_notification_schedule_fab.dart';
import 'package:mindful/ui/screens/home/statistics/tab_statistics.dart';
import 'package:mindful/ui/screens/home/notifications/tab_notifications.dart';
import 'package:mindful/ui/transitions/default_hero.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    this.initialTabIndex,
  });

  final int? initialTabIndex;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDonationDialog());
  }

  void _showDonationDialog() async {
    await Future.delayed(10.seconds);

    /// Add randomness (1 out of 10) to skip showing sometimes whenever possible
    final prob = Random().nextInt(10);
    debugPrint("Show donation dialog? : ${prob == 1}");
    if (!mounted || prob != 1) return;

    final isConfirm = await showConfirmationDialog(
      context: context,
      heroTag: HeroTags.donationDialogTag,
      title: context.locale.donation_card_title,
      info: context.locale.donation_card_info,
      icon: FluentIcons.handshake_20_regular,
      positiveLabel: context.locale.donation_card_button_donate,
    );

    if (!isConfirm) return;
    MethodChannelService.instance
        .launchUrl(AppConstants.gitHubDonationSectionUrl);
  }

  @override
  Widget build(BuildContext context) {
    final homeTab =
        ref.watch((mindfulSettingsProvider.select((v) => v.defaultHomeTab)));

    return PopScope(
      onPopInvokedWithResult: (didPop, _) => SystemNavigator.pop(),
      child: ScaffoldShell(
        // Old 4-tab indexes (dashboard, statistics, notifications, bedtime)
        // are mapped onto the 3 mockup tabs: Statistics, Blocking, Bedtime
        initialTab: const [0, 0, 0, 2][widget.initialTabIndex ?? homeTab.index],
        canGoBack: false,
        items: [
          NavbarItem(
            titleText: context.locale.statistics_tab_title,
            subtitleText: "Where your time goes today",
            icon: FluentIcons.data_pie_24_regular,
            filledIcon: FluentIcons.data_pie_24_filled,
            actions: const [_SettingsButton()],
            sliverBody: const TabStatistics(),
          ),
          NavbarItem(
            titleText: "Blocking",
            subtitleText: "Block apps and websites",
            icon: FluentIcons.shield_20_regular,
            filledIcon: FluentIcons.shield_20_filled,
            sliverBody: const TabBlocking(),
          ),
          NavbarItem(
            titleText: context.locale.bedtime_tab_title,
            subtitleText: "Wind down, wake up fresh",
            icon: FluentIcons.sleep_20_regular,
            filledIcon: FluentIcons.sleep_20_filled,
            fab: const BedtimeToggleButton(),
            sliverBody: const TabBedtime(),
          ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context) {
    return DefaultHero(
      tag: HeroTags.donationDialogTag,
      child: IconButton(
        icon: const Icon(FluentIcons.settings_20_filled),
        onPressed: () =>
            Navigator.of(context).pushNamed(AppRoutes.settingsPath),
      ),
    );
  }
}
