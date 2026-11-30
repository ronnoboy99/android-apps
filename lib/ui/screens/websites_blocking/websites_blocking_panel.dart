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
import 'package:mindful/config/hero_tags.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/providers/restrictions/wellbeing_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/content_section_header.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/dialogs/confirmation_dialog.dart';
import 'package:mindful/ui/permissions/accessibility_permission_card.dart';
import 'package:mindful/ui/screens/websites_blocking/add_website_field.dart';
import 'package:mindful/ui/screens/websites_blocking/sliver_blocked_websites_list.dart';
import 'package:mindful/ui/transitions/default_hero.dart';
import 'package:sliver_tools/sliver_tools.dart';

/// Sliver content of the "Websites" panel: adult filter card, blocked sites
/// list and the inline "Add a website" field. Used by the Blocking tab.
class WebsitesBlockingPanel extends ConsumerWidget {
  const WebsitesBlockingPanel({super.key});

  void _turnNsfwBlockerOn(BuildContext context, WidgetRef ref) async {
    final isConfirm = await showConfirmationDialog(
      context: context,
      icon: FluentIcons.video_prohibited_20_filled,
      heroTag: HeroTags.blockNsfwTileTag,
      title: context.locale.adult_content_heading,
      info: context.locale.block_nsfw_dialog_info,
      positiveLabel: context.locale.block_nsfw_dialog_button_block_anyway,
    );

    if (isConfirm) {
      ref.read(wellBeingProvider.notifier).switchBlockNsfwSites();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockNsfwSites =
        ref.watch(wellBeingProvider.select((v) => v.blockNsfwSites));
    final sitesCount =
        ref.watch(wellBeingProvider.select((v) => v.blockedWebsites.length));
    final haveAccessibilityPermission = ref.watch(
      permissionProvider.select((v) => v.haveAccessibilityPermission),
    );

    return MultiSliver(
      children: [
        const AccessibilityPermissionCard(),

        /// Adult content filter
        DefaultHero(
          tag: HeroTags.blockNsfwTileTag,
          child: DefaultListTile(
            margin: const EdgeInsets.only(top: 20),
            enabled: haveAccessibilityPermission && !blockNsfwSites,
            titleText: "Adult content filter",
            subtitleText: "Blocks adult websites in every app",
            switchValue: blockNsfwSites,
            onPressed: () => _turnNsfwBlockerOn(context, ref),
          ),
        ).sliver,

        /// Blocked websites header with count
        Row(
          children: [
            ContentSectionHeader(
              title: "Blocked websites",
              padding: const EdgeInsets.only(top: 24, bottom: 8),
            ),
            const Spacer(),
            StyledText(
              "$sitesCount ${sitesCount == 1 ? 'site' : 'sites'}",
              fontSize: 13,
              isSubtitle: true,
            ),
          ],
        ).sliver,

        const SliverBlockedWebsitesList(),

        const AddWebsiteField().sliver,
      ],
    );
  }
}
