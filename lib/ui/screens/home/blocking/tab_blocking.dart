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
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/models/usage_filter_model.dart';
import 'package:mindful/providers/apps/filtered_packages_provider.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/sliver_implicitly_animated_list.dart';
import 'package:mindful/ui/common/sliver_shimmer_list.dart';
import 'package:mindful/ui/common/sliver_tabs_bottom_padding.dart';
import 'package:mindful/core/enums/usage_type.dart';
import 'package:mindful/ui/screens/home/statistics/application_tile.dart';
import 'package:mindful/ui/screens/restriction_groups/restriction_groups_screen.dart';
import 'package:mindful/ui/screens/shorts_blocking/shorts_blocking_screen.dart';
import 'package:mindful/ui/screens/websites_blocking/websites_blocking_panel.dart';
import 'package:sliver_tools/sliver_tools.dart';

/// "Blocking" tab: Apps / Websites chips and the selected panel
class TabBlocking extends ConsumerStatefulWidget {
  const TabBlocking({super.key});

  @override
  ConsumerState<TabBlocking> createState() => _TabBlockingState();
}

class _TabBlockingState extends ConsumerState<TabBlocking> {
  bool _showWebsites = false;
  final _filter = UsageFilterModel.constant();

  @override
  Widget build(BuildContext context) {
    final apps = ref.watch(filteredPackagesProvider(_filter));

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        /// Apps | Websites chips
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              _Chip(
                label: "Apps",
                selected: !_showWebsites,
                onTap: () => setState(() => _showWebsites = false),
              ),
              const SizedBox(width: 8),
              _Chip(
                label: "Websites",
                selected: _showWebsites,
                onTap: () => setState(() => _showWebsites = true),
              ),
            ],
          ),
        ).sliver,

        if (_showWebsites)
          const WebsitesBlockingPanel()
        else
          MultiSliver(
            children: [
              DefaultListTile(
                margin: const EdgeInsets.only(top: 20),
                titleText: "Restriction groups",
                subtitleText: "Share one limit across apps",
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const RestrictionGroupsScreen(),
                )),
              ).sliver,
              DefaultListTile(
                titleText: "Shorts blocking",
                subtitleText: "Hide short-form video",
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ShortsBlockingScreen(),
                )),
              ).sliver,
              const SizedBox(height: 12).sliver,
              apps.isLoading
                  ? const SliverShimmerList(includeSubtitle: true)
                  : SliverImplicitlyAnimatedList<String>(
                      items: apps.value ?? [],
                      animationDurationMultiplier: 1.5,
                      keyBuilder: (item) => item,
                      itemBuilder: (context, i, package, itemPosition) =>
                          ApplicationTile(
                        packageName: package,
                        usageType: UsageType.screenUsage,
                        selectedDay: _filter.selectedDay,
                        position: itemPosition,
                      ),
                    ),
            ],
          ),

        const SliverTabsBottomPadding(),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.onSurface : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? scheme.surface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
