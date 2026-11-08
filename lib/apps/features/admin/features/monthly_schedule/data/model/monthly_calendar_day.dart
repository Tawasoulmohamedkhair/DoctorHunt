import 'availability_model.dart';
import 'monthly_doctor_schedule.dart';

class MonthlyCalendarDay {
  const MonthlyCalendarDay({required this.date, required this.entries});

  final DateTime date;
  final List<MonthlyCalendarDayEntry> entries;

  bool get hasSchedule => entries.isNotEmpty;
}

class MonthlyCalendarDayEntry {
  const MonthlyCalendarDayEntry({
    required this.doctor,
    required this.availability,
  });

  final MonthlyDoctorSchedule doctor;
  final AvailabilityModel availability;
}
