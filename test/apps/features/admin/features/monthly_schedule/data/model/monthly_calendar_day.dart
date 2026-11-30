import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MonthlyDoctorSchedule doctor;
  late AvailabilityModel availability;

  setUp(() {
    doctor = MonthlyDoctorSchedule(
      doctorId: 'doctor-1',
      doctorName: 'Ahmed',
      isActive: true,
      scheduleId: 'schedule-1',
      scheduleStatus: 'published',
      scheduleVersion: 1,
      availability: [],
    );

    availability = AvailabilityModel(
      id: 'availability-1',
      scheduleId: 'schedule-1',
      doctorId: 'doctor-1',
      medicalServiceId: 'service-1',
      workDate: DateTime(2026, 11, 15),
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '13:00:00',
      slotDurationMinutes: 30,
    );
  });

  group('MonthlyCalendarDay', () {
    test('should create an instance with the provided date and entries', () {
      final date = DateTime(2026, 11, 15);

      final entry = MonthlyCalendarDayEntry(
        doctor: doctor,
        availability: availability,
      );

      final day = MonthlyCalendarDay(date: date, entries: [entry]);

      expect(day.date, date);
      expect(day.entries, hasLength(1));
      expect(day.entries.first, same(entry));
    });

    test('hasSchedule should return true when entries exist', () {
      final day = MonthlyCalendarDay(
        date: DateTime(2026, 11, 15),
        entries: [
          MonthlyCalendarDayEntry(doctor: doctor, availability: availability),
        ],
      );

      expect(day.hasSchedule, isTrue);
    });

    test('hasSchedule should return false when entries are empty', () {
      final day = MonthlyCalendarDay(date: DateTime(2026, 11, 15), entries: []);

      expect(day.hasSchedule, isFalse);
    });
  });

  group('MonthlyCalendarDayEntry', () {
    test('should contain the correct doctor and availability', () {
      final entry = MonthlyCalendarDayEntry(
        doctor: doctor,
        availability: availability,
      );

      expect(entry.doctor, same(doctor));
      expect(entry.availability, same(availability));
    });

    test(
      'should preserve the relationship between doctor and availability',
      () {
        final entry = MonthlyCalendarDayEntry(
          doctor: doctor,
          availability: availability,
        );

        expect(entry.doctor.doctorId, availability.doctorId);
        expect(entry.doctor.scheduleId, availability.scheduleId);
      },
    );
  });
}
