import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_day_details.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/model/monthly_calendar_day.dart';
import 'calendar_day_cell.dart';

class MonthlyCalendarGrid extends StatelessWidget {
  const MonthlyCalendarGrid({
    required this.month,
    required this.days,
    super.key,
  });

  final DateTime month;
  final List<MonthlyCalendarDay> days;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    final firstWeekday = DateTime(month.year, month.month).weekday % 7;
    final totalCells = firstWeekday + days.length;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        _WeekdayHeader(locale: locale),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellHeight = constraints.maxWidth / 7;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: cellHeight,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: rowCount * 7,
              itemBuilder: (context, index) {
                final dayIndex = index - firstWeekday;

                if (dayIndex < 0 || dayIndex >= days.length) {
                  return const SizedBox.shrink();
                }

                final day = days[dayIndex];

                return CalendarDayCell(
                  day: day,
                  onTap: () {
                    showMonthlyScheduleDayDetails(context, day);
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader({required this.locale});

  final String locale;

  @override
  Widget build(BuildContext context) {
    final firstSunday = DateTime(2026, 1, 4);

    return Row(
      children: List.generate(7, (index) {
        final date = firstSunday.add(Duration(days: index));

        return Expanded(
          child: Center(
            child: Text(
              DateFormat('EEEEE', locale).format(date),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        );
      }),
    );
  }
}
