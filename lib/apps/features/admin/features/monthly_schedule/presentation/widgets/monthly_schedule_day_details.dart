import 'package:doctor_hunt/apps/router/app_routers.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/model/monthly_calendar_day.dart';
import 'doctor_schedule_tile.dart';

void showMonthlyScheduleDayDetails(
  BuildContext context,
  MonthlyCalendarDay day,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return MonthlyScheduleDayDetailsSheet(
        day: day,
        onDoctorTap: (doctorId) {
          Navigator.of(sheetContext).pop();

          AdminDoctorScheduleRoute(doctorId: doctorId).push(context);
        },
      );
    },
  );
}

class MonthlyScheduleDayDetailsSheet extends StatelessWidget {
  const MonthlyScheduleDayDetailsSheet({
    required this.day,
    required this.onDoctorTap,
    super.key,
  });

  final MonthlyCalendarDay day;
  final ValueChanged<String> onDoctorTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, d MMMM yyyy', locale).format(day.date),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            if (!day.hasSchedule)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    t.noScheduleForThisDay,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: day.entries.length,
                  itemBuilder: (context, index) {
                    final entry = day.entries[index];

                    return DoctorScheduleTile(
                      entry: entry,
                      onTap: () => onDoctorTap(entry.doctor.doctorId),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
