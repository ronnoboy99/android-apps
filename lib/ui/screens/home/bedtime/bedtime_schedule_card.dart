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
import 'package:mindful/core/utils/widget_utils.dart';
import 'package:mindful/providers/restrictions/bedtime_provider.dart';
import 'package:mindful/ui/common/rounded_container.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/common/time_period_start_end_cards.dart';

/// The "Schedule" hero card: a blue -> navy gradient panel (matching the
/// Mindful redesign) containing the editable start/end time pickers,
/// total duration and the active-days selector.
class BedtimeScheduleCard extends ConsumerWidget {
  const BedtimeScheduleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isScheduleOn =
        ref.watch(bedtimeScheduleProvider.select((v) => v.isScheduleOn));

    final startTime =
        ref.watch(bedtimeScheduleProvider.select((v) => v.scheduleStartTime));

    final endTime =
        ref.watch(bedtimeScheduleProvider.select((v) => v.scheduleEndTime));

    final totalDuration = ref.watch(bedtimeScheduleProvider
        .select((v) => v.scheduleDurationInMins.minutes));

    final scheduleDays = ref
        .watch(bedtimeScheduleProvider.select((value) => value.scheduleDays));

    return RoundedContainer(
      circularRadius: 24,
      borderRadius: getBorderRadiusFromPosition(ItemPosition.top),
      padding: const EdgeInsets.all(16),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: AppColors.heroGradient,
      ),

      /// Everything inside the hero card defaults to white text/icons so we
      /// don't have to touch the shared TimeCard/StyledText widgets.
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Theme(
          data: Theme.of(context).copyWith(
            disabledColor: Colors.white54,
            hintColor: Colors.white70,
            focusColor: Colors.white24,
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  onSurface: Colors.white,
                  onSurfaceVariant: Colors.white70,
                  surface: Colors.white,
                  primary: Colors.white,
                ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Schedule start time
              TimePeriodStartEndCards(
                enabled: !isScheduleOn,
                bgColor: Colors.white.withValues(alpha: 0.12),
                startTime: startTime,
                endTime: endTime,
                onStartTimeChanged:
                    ref.read(bedtimeScheduleProvider.notifier).setBedtimeStart,
                onEndTimeChanged:
                    ref.read(bedtimeScheduleProvider.notifier).setBedtimeEnd,
              ),

              /// Total calculated bedtime duration
              16.vBox,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Expanded(child: Divider(color: Colors.white24)),
                  12.hBox,
                  StyledText(
                    totalDuration.toTimeFull(context),
                    color: Colors.white,
                  ),
                  12.hBox,
                  const Expanded(child: Divider(color: Colors.white24)),
                ],
              ),

              /// Schedule selected Days, squircle chips matching the
              /// redesign's "light" (on dark) control style.
              24.vBox,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  7,
                  (index) => Expanded(
                    child: RoundedContainer(
                      circularRadius: 14,
                      height: 44,
                      width: 44,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      color: scheduleDays[index]
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.18),
                      onPressed: isScheduleOn
                          ? null
                          : () => ref
                              .read(bedtimeScheduleProvider.notifier)
                              .toggleScheduleDay(index),
                      child: StyledText(
                        AppConstants.daysShort(context)[index],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                        color: scheduleDays[index]
                            ? AppColors.navy
                            : Colors.white70,
                      ).centered,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
