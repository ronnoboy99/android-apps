/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/enums/item_position.dart';
import 'package:mindful/core/enums/usage_type.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_date_time.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/core/utils/date_time_utils.dart';
import 'package:mindful/config/app_colors.dart';
import 'package:mindful/models/app_info.dart';
import 'package:mindful/providers/usage/dated_apps_usage_provider.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/core/extensions/ext_duration.dart';
import 'package:mindful/core/extensions/ext_int.dart';
import 'package:mindful/models/usage_filter_model.dart';
import 'package:mindful/models/usage_model.dart';
import 'package:mindful/providers/restrictions/apps_restrictions_provider.dart';
import 'package:mindful/providers/apps/apps_info_provider.dart';
import 'package:mindful/providers/usage/weekly_app_usage_provider.dart';
import 'package:mindful/providers/shared_unique_data_provider.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/scaffold_shell.dart';
import 'package:mindful/ui/common/sliver_usage_cards.dart';
import 'package:mindful/ui/common/sliver_usage_chart_panel.dart';
import 'package:mindful/ui/screens/app_dashboard/emergency_fab.dart';
import 'package:mindful/ui/common/content_section_header.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/common/application_icon.dart';
import 'package:mindful/ui/screens/app_dashboard/app_dashboard_restrictions.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppDashboardScreen extends ConsumerStatefulWidget {
  /// App dashboard screen containing detailed usage along with quick actions based on the provided app
  const AppDashboardScreen({
    super.key,
    required this.packageName,
    this.initialUsageType,
    this.selectedDay,
  });

  final String packageName;
  final UsageType? initialUsageType;
  final DateTime? selectedDay;

  @override
  ConsumerState<AppDashboardScreen> createState() => _AppDashboardScreenState();
}

class _AppDashboardScreenState extends ConsumerState<AppDashboardScreen> {
  bool _isPoppingTriggered = false;
  late UsageFilterModel _filter = UsageFilterModel(
    selectedDay: widget.selectedDay ?? dateToday,
    selectedWeek: (widget.selectedDay ?? dateToday).weekRange,
    usageType: widget.initialUsageType ?? UsageType.screenUsage,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.packageName.isEmpty) {
        Navigator.of(context).maybePop();
      }
    });
  }

  /// This callback will be invoked after a frame is rendered only when
  /// the app info provider is initialized and loaded successfully
  void _postFrameCallback(bool isAppValid) {
    if (_isPoppingTriggered || isAppValid) return;
    _isPoppingTriggered = true;

    /// maybe first frame is rendering so call it after completion
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async {
        context.showSnackAlert(
          context.locale.app_info_none_warning,
        );

        /// Let the snackbar appear then go back
        await Future.delayed(1.seconds);
        if (!mounted) return;

        /// Either go back if navigator can pop or go to home screen
        context.popOrPushReplace(AppRoutes.homePath);
      },
    );
  }

  void _includeExcludeApp(String appName, bool isExcluded) {
    ref.read(sharedUniqueDataProvider.notifier).includeExcludeApp(
          widget.packageName,
          !isExcluded,
        );

    context.showSnackAlert(
      isExcluded
          ? context.locale.app_include_to_stats_snack_alert(appName)
          : context.locale.app_excluded_from_stats_snack_alert(appName),
      icon: isExcluded
          ? FluentIcons.phone_20_filled
          : FluentIcons.phone_dismiss_20_filled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appInfo = ref.watch(
            appsInfoProvider.select((v) => v.value?[widget.packageName])) ??
        AppInfo.placeHolder(widget.packageName);

    final weeklyUsages = ref.watch(
        weeklyAppUsageProvider((widget.packageName, _filter.selectedWeek)));

    final appTimer = ref.watch(appsRestrictionsProvider
            .select((value) => value[widget.packageName]?.timerSec)) ??
        0;

    final isPurged =
        appTimer > 0 && appTimer <= (weeklyUsages[dateToday]?.screenTime ?? 0);

    final todayTotal = ref.watch(appsUsageProvider(dateToday).select((v) =>
            v.value?.values.fold<int>(0, (a, u) => a + u.screenTime))) ??
        0;
    final todayShare = todayTotal <= 0
        ? 0.0
        : ((weeklyUsages[dateToday]?.screenTime ?? 0) / todayTotal) * 100;

    final isExcludedFromStats = ref.watch(sharedUniqueDataProvider
        .select((v) => v.excludedApps.contains(widget.packageName)));

    final isNetworkOnlyApp =
        widget.packageName == AppConstants.removedAppPackage ||
            widget.packageName == AppConstants.tetheringAppPackage;

    /// Add post frame callback after loading
    if (ref.watch(appsInfoProvider.select((v) => v.hasValue))) {
      _postFrameCallback(appInfo.name.isNotEmpty);
    }

    return Skeletonizer.zone(
      enabled: appInfo.name.isEmpty,
      ignorePointers: false,
      child: ScaffoldShell(
        items: [
          NavbarItem(
            icon: FluentIcons.data_pie_20_regular,
            filledIcon: FluentIcons.data_pie_20_filled,
            titleText: appInfo.name.isEmpty
                ? context.locale.dashboard_tab_title
                : appInfo.name,
            subtitleText: "App dashboard",
            fab: const EmergencyFAB(),
            sliverBody: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                /// Used today hero card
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
                      const StyledText("Used today",
                          fontSize: 13, color: Colors.white),
                      6.vBox,
                      Skeleton.leaf(
                        child: StyledText(
                          (weeklyUsages[dateToday]?.screenTime ?? 0)
                              .seconds
                              .toTimeFull(context),
                          fontSize: 34,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      4.vBox,
                      StyledText(
                        "${todayShare.round()}% of your screen time",
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ).sliver,

                isNetworkOnlyApp
                    ? StyledText(
                        context.locale
                            .custom_apps_quick_actions_unavailable_warning,
                        fontSize: 14,
                      ).sliver
                    : AppDashboardRestrictions(
                        appInfo: appInfo,
                        appTimer: appTimer,
                        isPurged: isPurged,
                      ),

                const SliverTabsBottomPadding(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Column _buildTitle(
    double percentage,
    AppInfo appInfo,
    bool isPurged,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// App icon
        Opacity(
          opacity: percentage,
          child: ApplicationIcon(
            size: 16 * percentage,
            appInfo: appInfo,
            isGrayedOut: isPurged,
          ),
        ),
        6.vBox,

        /// App package
        Opacity(
          opacity: percentage,
          child: StyledText(
            widget.packageName,
            color: Theme.of(context).hintColor,
            height: 1,
            fontSize: 7 * percentage,
          ),
        ),

        /// App name
        AppBarTitle(
          titleText: appInfo.name.isEmpty
              ? context.locale.dashboard_tab_title
              : appInfo.name,
        ),
      ],
    );
  }
}
