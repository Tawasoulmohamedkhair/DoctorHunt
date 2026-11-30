import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final availability = AvailabilityModel(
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

  group('MonthlyDoctorSchedule', () {
    test('hasSchedule should return true when scheduleId exists', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: [availability],
      );

      expect(doctor.hasSchedule, isTrue);
    });

    test('hasSchedule should return false when scheduleId is null', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: null,
        scheduleStatus: null,
        scheduleVersion: null,
        availability: [],
      );

      expect(doctor.hasSchedule, isFalse);
    });

    test('isPublished should return true for published status', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: [],
      );

      expect(doctor.isPublished, isTrue);
      expect(doctor.isDraft, isFalse);
    });

    test('isDraft should return true for draft status', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'draft',
        scheduleVersion: 2,
        availability: [],
      );

      expect(doctor.isDraft, isTrue);
      expect(doctor.isPublished, isFalse);
    });

    test('availabilityCount should return correct count', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: [availability, availability],
      );

      expect(doctor.availabilityCount, 2);
    });

    test('should return zero availabilityCount when list is empty', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: null,
        scheduleStatus: null,
        scheduleVersion: null,
        availability: [],
      );

      expect(doctor.availabilityCount, 0);
    });
  });

  group('MonthlyCalendarDay', () {
    test('hasSchedule should return true when entries exist', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: [availability],
      );

      final day = MonthlyCalendarDay(
        date: DateTime(2026, 11, 15),
        entries: [
          MonthlyCalendarDayEntry(doctor: doctor, availability: availability),
        ],
      );

      expect(day.hasSchedule, isTrue);
      expect(day.entries.length, 1);
    });

    test('hasSchedule should return false when entries are empty', () {
      final day = MonthlyCalendarDay(date: DateTime(2026, 11, 15), entries: []);

      expect(day.hasSchedule, isFalse);
    });
  });
}
