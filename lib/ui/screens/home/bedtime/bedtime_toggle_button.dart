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
import 'package:mindful/providers/restrictions/bedtime_provider.dart';
import 'package:mindful/ui/common/default_fab_button.dart';
import 'package:mindful/ui/screens/home/bedtime/tab_bedtime.dart';

/// Full-width "Start bedtime now" pill pinned above the nav bar
class BedtimeToggleButton extends ConsumerWidget {
  const BedtimeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isScheduleOn =
        ref.watch(bedtimeScheduleProvider.select((v) => v.isScheduleOn));

    return DefaultFabButton(
      wide: true,
      icon: FluentIcons.sleep_20_filled,
      label: isScheduleOn ? "Stop bedtime" : "Start bedtime now",
      onPressed: () => TabBedtime.setScheduleStatus(ref, context, !isScheduleOn),
    );
  }
}
