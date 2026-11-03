import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class ScheduleCalendar extends StatelessWidget {
  const ScheduleCalendar({
    super.key,
    required this.selectedMonth,
    required this.selectedDate,
    required this.state,
    required this.sourceRows,
    required this.isBusy,
    required this.onDaySelected,
  });

  final DateTime selectedMonth;
  final DateTime selectedDate;
  final ScheduleState state;
  final List<Map<String, dynamic>> sourceRows;
  final bool isBusy;
  final ValueChanged<DateTime> onDaySelected;

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  Widget _buildCalendarDay(BuildContext context, DateTime date) {
    final dateKey = _formatDate(date);

    final hasWorkingDay = sourceRows.any(
      (row) => row['work_date']?.toString().startsWith(dateKey) ?? false,
    );

    final dayOfWeek = date.weekday % 7;

    final isOpen = state.operatingHours.any((row) {
      return row.dayOfWeek == dayOfWeek && row.isOpen;
    });

    final isSelected = _isSameDate(date, selectedDate);
    final isFriday = date.weekday == DateTime.friday;
    final isClosed = !isOpen;

    final backgroundColor = isSelected
        ? AppColors.success
        : hasWorkingDay
        ? const Color(0xFFE1F8ED)
        : isClosed
        ? AppColors.surfaceRed
        : const Color(0xFFF3F8F5);

    final foregroundColor = isSelected
        ? AppColors.white
        : isFriday
        ? AppColors.danger
        : AppColors.black;

    return Container(
      margin: const EdgeInsets.all(1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected ? AppColors.successDark : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${date.day}',
              style: context.regularPx11.copyWith(
                fontSize: context.sp(11),
                fontWeight: isSelected || hasWorkingDay
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: foregroundColor,
                height: 1,
              ),
            ),
            if (hasWorkingDay)
              Icon(
                Icons.check_circle,
                size: 8,
                color: isSelected ? AppColors.white : AppColors.successDark,
              )
            else if (isClosed)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.white : AppColors.dangerMuted,
                  shape: BoxShape.circle,
                ),
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(12)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceGreenAlt),
      ),
      child: Column(
        children: [
          TableCalendar<void>(
            firstDay: DateTime(2000, 1, 1),
            lastDay: DateTime(2100, 12, 31),
            focusedDay: selectedMonth,
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            daysOfWeekVisible: true,
            availableGestures: AvailableGestures.none,
            rowHeight: context.h(54),
            daysOfWeekHeight: context.h(32),
            selectedDayPredicate: (day) => _isSameDate(day, selectedDate),
            onDaySelected: (selectedDay, focusedDay) {
              if (isBusy) return;

              onDaySelected(
                DateTime(selectedDay.year, selectedDay.month, selectedDay.day),
              );
            },
            calendarStyle: const CalendarStyle(
              outsideDaysVisible: false,
              cellMargin: EdgeInsets.all(2),
              cellPadding: EdgeInsets.zero,
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: context.semiBoldPx11.copyWith(
                color: AppColors.black,
              ),
              weekendStyle: context.semiBoldPx11.copyWith(
                color: AppColors.black,
              ),
            ),
            calendarBuilders: CalendarBuilders<void>(
              defaultBuilder: (context, day, focusedDay) {
                return _buildCalendarDay(context, day);
              },
              selectedBuilder: (context, day, focusedDay) {
                return _buildCalendarDay(context, day);
              },
              todayBuilder: (context, day, focusedDay) {
                return _buildCalendarDay(context, day);
              },
              dowBuilder: (context, day) {
                final weekdays = [
                  t.mondayShort,
                  t.tuesdayShort,
                  t.wednesdayShort,
                  t.thursdayShort,
                  t.fridayShort,
                  t.saturdayShort,
                  t.sundayShort,
                ];

                return Center(
                  child: Text(
                    weekdays[day.weekday - 1],
                    style: context.semiBoldPx11.copyWith(
                      color: AppColors.black,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _CalendarLegend(color: AppColors.success, label: t.workingDay),
              _CalendarLegend(
                color: AppColors.surfaceRed,
                label: t.clinicClosed,
              ),
              _CalendarLegend(
                color: AppColors.surfaceGreenAlt,
                label: t.available,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: context.regularPx10.copyWith(color: AppColors.black),
        ),
      ],
    );
  }
}
