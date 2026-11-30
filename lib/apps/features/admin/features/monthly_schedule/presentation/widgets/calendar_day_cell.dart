import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../data/model/monthly_calendar_day.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({required this.day, required this.onTap, super.key});

  final MonthlyCalendarDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final hasPublished = day.entries.any((entry) => entry.doctor.isPublished);

    final hasDraft = day.entries.any((entry) => entry.doctor.isDraft);

    return Material(
      color: day.hasSchedule
          ? theme.colorScheme.primary.withValues(alpha: 0.06)
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.date.day}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (day.hasSchedule) ...[
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasPublished) const _StatusDot(color: AppColors.primaryDark),
                      if (hasPublished && hasDraft) const SizedBox(width: 4),
                      if (hasDraft)  _StatusDot(color: AppColors.yellow),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.entries.length}',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
