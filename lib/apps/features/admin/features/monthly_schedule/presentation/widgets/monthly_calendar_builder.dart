import '../../data/model/monthly_calendar_day.dart';
import '../../data/model/monthly_doctor_schedule.dart';

class MonthlyCalendarBuilder {
  const MonthlyCalendarBuilder._();

  static List<MonthlyCalendarDay> build({
    required List<MonthlyDoctorSchedule> doctors,
    required DateTime month,
  }) {
    final normalizedMonth = DateTime(month.year, month.month);

    final daysInMonth = DateTime(
      normalizedMonth.year,
      normalizedMonth.month + 1,
      0,
    ).day;

    final entriesByDay = <int, List<MonthlyCalendarDayEntry>>{};

    for (final doctor in doctors) {
      for (final availability in doctor.availability) {
        final workDate = availability.workDate;

        if (workDate.year != normalizedMonth.year ||
            workDate.month != normalizedMonth.month) {
          continue;
        }

        final day = workDate.day;

        entriesByDay.putIfAbsent(day, () => []);

        entriesByDay[day]!.add(
          MonthlyCalendarDayEntry(doctor: doctor, availability: availability),
        );
      }
    }

    return List<MonthlyCalendarDay>.unmodifiable(
      List.generate(daysInMonth, (index) {
        final day = index + 1;

        return MonthlyCalendarDay(
          date: DateTime(normalizedMonth.year, normalizedMonth.month, day),
          entries: List.unmodifiable(entriesByDay[day] ?? const []),
        );
      }),
    );
  }
}
