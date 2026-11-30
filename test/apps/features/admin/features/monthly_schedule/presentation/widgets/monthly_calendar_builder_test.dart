import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_calendar_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MonthlyCalendarBuilder', () {
    AvailabilityModel createAvailability({
      String id = 'availability-1',
      String doctorId = 'doctor-1',
      DateTime? workDate,
    }) {
      return AvailabilityModel(
        id: id,
        scheduleId: 'schedule-1',
        doctorId: doctorId,
        medicalServiceId: 'service-1',
        workDate: workDate ?? DateTime(2026, 11, 10),
        shift: 'morning',
        startTime: '09:00:00',
        endTime: '12:00:00',
        slotDurationMinutes: 30,
      );
    }

    MonthlyDoctorSchedule createDoctor({
      String doctorId = 'doctor-1',
      String doctorName = 'Doctor One',
      List<AvailabilityModel> availability = const [],
    }) {
      return MonthlyDoctorSchedule(
        doctorId: doctorId,
        doctorName: doctorName,
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: availability,
      );
    }

    test('returns all days of a 31-day month', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 1, 15),
      );

      expect(result, hasLength(31));
      expect(result.first.date, DateTime(2026, 1, 1));
      expect(result.last.date, DateTime(2026, 1, 31));
    });

    test('returns 30 days for a 30-day month', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 4),
      );

      expect(result, hasLength(30));
    });

    test('returns 28 days for February in a non-leap year', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 2),
      );

      expect(result, hasLength(28));
    });

    test('returns 29 days for February in a leap year', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2028, 2),
      );

      expect(result, hasLength(29));
    });

    test('normalizes the provided month to the first day', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 11, 20),
      );

      expect(result.first.date, DateTime(2026, 11, 1));
    });

    test('creates empty entries for days without availability', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 11),
      );

      expect(result, hasLength(30));
      expect(result.every((day) => day.entries.isEmpty), isTrue);
      expect(result.every((day) => !day.hasSchedule), isTrue);
    });

    test('adds availability to the correct calendar day', () {
      final doctor = createDoctor(
        availability: [createAvailability(workDate: DateTime(2026, 11, 12))],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [doctor],
        month: DateTime(2026, 11),
      );

      expect(result[11].entries, hasLength(1));
      expect(result[11].entries.first.doctor.doctorId, 'doctor-1');
      expect(result[11].entries.first.availability.id, 'availability-1');

      expect(result[10].entries, isEmpty);
      expect(result[12].entries, isEmpty);
    });

    test('groups multiple availability entries on the same day', () {
      final doctor = createDoctor(
        availability: [
          createAvailability(
            id: 'availability-1',
            workDate: DateTime(2026, 11, 10),
          ),
          createAvailability(
            id: 'availability-2',
            workDate: DateTime(2026, 11, 10),
          ),
        ],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [doctor],
        month: DateTime(2026, 11),
      );

      expect(result[9].entries, hasLength(2));
      expect(result[9].entries.map((entry) => entry.availability.id), [
        'availability-1',
        'availability-2',
      ]);
    });

    test('groups availability from multiple doctors on the same day', () {
      final firstDoctor = createDoctor(
        doctorId: 'doctor-1',
        doctorName: 'Doctor One',
        availability: [
          createAvailability(
            id: 'availability-1',
            doctorId: 'doctor-1',
            workDate: DateTime(2026, 11, 15),
          ),
        ],
      );

      final secondDoctor = createDoctor(
        doctorId: 'doctor-2',
        doctorName: 'Doctor Two',
        availability: [
          createAvailability(
            id: 'availability-2',
            doctorId: 'doctor-2',
            workDate: DateTime(2026, 11, 15),
          ),
        ],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [firstDoctor, secondDoctor],
        month: DateTime(2026, 11),
      );

      expect(result[14].entries, hasLength(2));
      expect(result[14].entries.map((entry) => entry.doctor.doctorId), [
        'doctor-1',
        'doctor-2',
      ]);
    });

    test('ignores availability belonging to another month', () {
      final doctor = createDoctor(
        availability: [
          createAvailability(
            id: 'previous-month',
            workDate: DateTime(2026, 10, 31),
          ),
          createAvailability(
            id: 'current-month',
            workDate: DateTime(2026, 11, 10),
          ),
          createAvailability(id: 'next-month', workDate: DateTime(2026, 12, 1)),
        ],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [doctor],
        month: DateTime(2026, 11),
      );

      final allEntries = result.expand((day) => day.entries).toList();

      expect(allEntries, hasLength(1));
      expect(allEntries.first.availability.id, 'current-month');
    });

    test('ignores availability belonging to another year', () {
      final doctor = createDoctor(
        availability: [
          createAvailability(
            id: 'previous-year',
            workDate: DateTime(2025, 11, 10),
          ),
          createAvailability(
            id: 'current-year',
            workDate: DateTime(2026, 11, 10),
          ),
        ],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [doctor],
        month: DateTime(2026, 11),
      );

      expect(result[9].entries, hasLength(1));
      expect(result[9].entries.first.availability.id, 'current-year');
    });

    test('preserves doctors and availability order', () {
      final firstDoctor = createDoctor(
        doctorId: 'doctor-1',
        availability: [
          createAvailability(
            id: 'first',
            doctorId: 'doctor-1',
            workDate: DateTime(2026, 11, 10),
          ),
        ],
      );

      final secondDoctor = createDoctor(
        doctorId: 'doctor-2',
        availability: [
          createAvailability(
            id: 'second',
            doctorId: 'doctor-2',
            workDate: DateTime(2026, 11, 10),
          ),
        ],
      );

      final result = MonthlyCalendarBuilder.build(
        doctors: [firstDoctor, secondDoctor],
        month: DateTime(2026, 11),
      );

      expect(result[9].entries.map((entry) => entry.doctor.doctorId), [
        'doctor-1',
        'doctor-2',
      ]);
    });

    test('returns an unmodifiable calendar list', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 11),
      );

      expect(() => result.add(result.first), throwsUnsupportedError);
    });

   test('returns unmodifiable entries for each day', () {
      final result = MonthlyCalendarBuilder.build(
        doctors: [],
        month: DateTime(2026, 11),
      );

      expect(
        () => result.first.entries.add(
          MonthlyCalendarDayEntry(
            doctor: createDoctor(),
            availability: createAvailability(),
          ),
        ),
        throwsUnsupportedError,
      );
    });
  });
}
