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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_date_time.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/core/utils/provider_utils.dart';
import 'package:mindful/models/usage_filter_model.dart';
import 'package:mindful/models/usage_model.dart';
import 'package:mindful/providers/usage/weekly_device_usage_provider.dart';
import 'package:mindful/providers/apps/apps_info_provider.dart';
import 'package:mindful/providers/apps/filtered_packages_provider.dart';
import 'package:mindful/providers/usage/todays_apps_usage_provider.dart';
import 'package:mindful/providers/usage/dated_apps_usage_provider.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/default_refresh_indicator.dart';
import 'package:mindful/ui/common/content_section_header.dart';
import 'package:mindful/ui/common/sliver_implicitly_animated_list.dart';
import 'package:mindful/ui/common/sliver_usage_chart_panel.dart';
import 'package:mindful/ui/common/sliver_usage_cards.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';
import 'package:mindful/ui/screens/home/statistics/application_tile.dart';
import 'package:mindful/ui/common/sliver_shimmer_list.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sliver_tools/sliver_tools.dart';

class TabStatistics extends ConsumerStatefulWidget {
  const TabStatistics({
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _TabStatisticsState();
}

class _TabStatisticsState extends ConsumerState<TabStatistics> {
  UsageFilterModel _filter = UsageFilterModel.constant(includeAll: false);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    /// Aggregated usage for whole week on the basis of full day
    final weeklyUsages =
        ref.watch(weeklyDeviceUsageProvider(_filter.selectedWeek));

    /// Filtered and sorted apps based on usage type and day of this week
    final filteredApps = ref.watch(filteredPackagesProvider(_filter));

    /// Fractions of total screen time for the top 5 apps (segmented bar)
    final dayUsage = ref.watch(appsUsageProvider(_filter.selectedDay)).value;
    final total = dayUsage?.values.fold<int>(0, (a, u) => a + u.screenTime) ?? 0;
    final shares = (filteredApps.value ?? [])
        .take(5)
        .map((p) => total <= 0
            ? 0.0
            : ((dayUsage?[p]?.screenTime ?? 0) / total).toDouble())
        .toList();

    return DefaultRefreshIndicator(
      onRefresh: () async {
        setState(() => _isLoading = true);

        /// Refresh apps info and todays usage
        ref.read(appsInfoProvider.notifier).refreshAppsInfo();
        await ref.read(todaysAppsUsageProvider.notifier).refreshTodaysUsage();

        if (!mounted) return;
        setState(() => _isLoading = false);
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          /// Summary card with segmented share bar
          SliverSkeletonizer.zone(
            enabled: _isLoading,
            child: SliverUsageCards(
              usageType: _filter.usageType,
              usage: weeklyUsages[_filter.selectedDay] ?? const UsageModel(),
              showSelector: false,
              segments: shares,
              onUsageTypeChanged: (_) {},
            ),
          ),

          /// Share header
          ContentSectionHeader(
            title: "Share of screen time",
            padding: const EdgeInsets.only(top: 24, bottom: 8),
          ).sliver,

          /// Most used apps list
          SliverAnimatedSwitcher(
            duration: AppConstants.defaultAnimDuration,
            switchInCurve: AppConstants.defaultCurve,
            switchOutCurve: AppConstants.defaultCurve.flipped,
            child: filteredApps.isLoading
                ? const SliverShimmerList(includeSubtitle: true)
                : SliverImplicitlyAnimatedList<String>(
                    items: filteredApps.value ?? [],
                    animationDurationMultiplier: 1.5,
                    keyBuilder: (item) => item,
                    itemBuilder: (context, i, package, itemPosition) =>
                        ApplicationTile(
                      packageName: package,
                      usageType: _filter.usageType,
                      selectedDay: _filter.selectedDay,
                      position: itemPosition,
                      rank: i,
                    ),
                  ),
          ),

          const SliverTabsBottomPadding(),
        ],
      ),
    );
  }
}
