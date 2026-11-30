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
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/app_colors.dart';
import 'package:mindful/core/enums/item_position.dart';
import 'package:mindful/core/extensions/ext_duration.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/core/extensions/ext_widget.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/providers/restrictions/bedtime_provider.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/core/database/adapters/time_of_day_adapter.dart';
import 'package:mindful/ui/screens/home/bedtime/tab_bedtime.dart';

/// Bedtime hero (Schedule switch + time range) followed by the weekday chips,
/// exactly like the Bedtime mockup.
class BedtimeScheduleCard extends ConsumerWidget {
  const BedtimeScheduleCard({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref, {
    required bool isStart,
    required TimeOfDayAdapter initial,
    required bool locked,
  }) async {
    if (locked) return;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final t = TimeOfDayAdapter(hour: picked.hour, minute: picked.minute);
    final n = ref.read(bedtimeScheduleProvider.notifier);
    isStart ? n.setBedtimeStart(t) : n.setBedtimeEnd(t);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isScheduleOn =
        ref.watch(bedtimeScheduleProvider.select((v) => v.isScheduleOn));
    final startTime =
        ref.watch(bedtimeScheduleProvider.select((v) => v.scheduleStartTime));
    final endTime =
        ref.watch(bedtimeScheduleProvider.select((v) => v.scheduleEndTime));
    final shouldStartDnd =
        ref.watch(bedtimeScheduleProvider.select((v) => v.shouldStartDnd));
    final scheduleDays = ref
        .watch(bedtimeScheduleProvider.select((value) => value.scheduleDays));
    final scheme = Theme.of(context).colorScheme;

    const timeStyle = TextStyle(
      color: Colors.white,
      fontSize: 30,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        8.vBox,
        RoundedContainer(
          circularRadius: 24,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(22),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.heroGradient,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const StyledText("Schedule",
                      fontSize: 13, color: Colors.white),
                  Switch(
                    value: isScheduleOn,
                    onChanged: (v) =>
                        TabBedtime.setScheduleStatus(ref, context, v),
                    activeTrackColor: Colors.white,
                    activeThumbColor: AppColors.navy,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.4),
                    inactiveThumbColor: Colors.white,
                  ),
                ],
              ),
              10.vBox,

              /// Tap start or end to change it
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _pick(context, ref,
                        isStart: true,
                        initial: startTime,
                        locked: isScheduleOn),
                    child: Text(startTime.format(context), style: timeStyle),
                  ),
                  const Text(" – ", style: timeStyle),
                  GestureDetector(
                    onTap: () => _pick(context, ref,
                        isStart: false,
                        initial: endTime,
                        locked: isScheduleOn),
                    child: Text(endTime.format(context), style: timeStyle),
                  ),
                ],
              ),
              4.vBox,
              StyledText(
                shouldStartDnd
                    ? "Apps paused and Do Not Disturb on"
                    : "Apps paused",
                fontSize: 13,
                color: Colors.white,
              ),
            ],
          ),
        ),
        20.vBox,

        /// Schedule days
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            7,
            (index) => RoundedContainer(
              circularRadius: 14,
              height: 44,
              width: 44,
              color: scheduleDays[index]
                  ? scheme.onSurface
                  : scheme.surfaceContainer,
              onPressed: isScheduleOn
                  ? null
                  : () => ref
                      .read(bedtimeScheduleProvider.notifier)
                      .toggleScheduleDay(index),
              child: StyledText(
                AppConstants.daysShort(context)[index],
                fontSize: 13,
                fontWeight:
                    scheduleDays[index] ? FontWeight.w600 : FontWeight.w400,
                textAlign: TextAlign.center,
                color: scheduleDays[index]
                    ? scheme.surface
                    : AppColors.slateDark,
              ).centered,
            ),
          ),
        ),
      ],
    );
  }
}
