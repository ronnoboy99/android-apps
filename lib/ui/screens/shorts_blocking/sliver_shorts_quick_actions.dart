/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mindful/core/enums/item_position.dart';
import 'package:mindful/core/enums/platform_features.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/providers/restrictions/wellbeing_provider.dart';
import 'package:mindful/providers/system/parental_controls_provider.dart';
import 'package:mindful/ui/common/default_expandable_list_tile.dart';
import 'package:mindful/ui/common/default_list_tile.dart';
import 'package:mindful/ui/common/styled_text.dart';

class SliverShortsQuickActions extends ConsumerWidget {
  const SliverShortsQuickActions({
    super.key,
    required this.haveNecessaryPerms,
  });

  final bool haveNecessaryPerms;

  void _toggleFeature(
    BuildContext context,
    WidgetRef ref,
    List<PlatformFeatures> blockedFeatures,
    PlatformFeatures feature,
  ) {
    final isInvincibleRestricted = ref.read(parentalControlsProvider
            .select((v) => v.isInvincibleModeOn && v.includeShortsTimer)) &&
        !ref
            .read(parentalControlsProvider.notifier)
            .isBetweenInvincibleWindow &&
        ref.read(wellBeingProvider.select((v) => v.allowedShortsTimeSec > 0));

    /// If restricted by invincible mode
    if (isInvincibleRestricted && blockedFeatures.contains(feature)) {
      context.showSnackAlert(context.locale.invincible_mode_snack_alert);
      return;
    }

    ref.read(wellBeingProvider.notifier).insertRemoveBlockedFeature(feature);
  }

  Widget _buildIcon(BuildContext context, String path) => Opacity(
        opacity: haveNecessaryPerms ? 1 : 0.5,
        child: SvgPicture.asset(
          path,
          colorFilter: ColorFilter.mode(
            Theme.of(context).iconTheme.color ?? Colors.grey,
            BlendMode.srcIn,
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockedFeatures =
        ref.watch(wellBeingProvider.select((v) => v.blockedFeatures));

    Widget toggle(String title, String subtitle, PlatformFeatures feature,
            {bool first = false}) =>
        DefaultListTile(
          margin: EdgeInsets.only(top: first ? 20 : 12),
          enabled: haveNecessaryPerms,
          titleText: title,
          subtitleText: subtitle,
          switchValue: blockedFeatures.contains(feature),
          onPressed: () =>
              _toggleFeature(context, ref, blockedFeatures, feature),
        );

    return SliverList.list(
      children: [
        toggle("Instagram Reels", "Hide the Reels tab",
            PlatformFeatures.instagramReels,
            first: true),
        toggle("YouTube Shorts", "Hide the Shorts shelf",
            PlatformFeatures.youtubeShorts),
        toggle("Facebook Reels", "Hide Reels in the feed",
            PlatformFeatures.facebookReels),
        toggle("Snapchat Spotlight", "Hide Spotlight",
            PlatformFeatures.snapchatSpotlight),
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: StyledText(
            "Requires the accessibility permission.",
            fontSize: 13,
            isSubtitle: true,
          ),
        ),
      ],
    );
  }
}
