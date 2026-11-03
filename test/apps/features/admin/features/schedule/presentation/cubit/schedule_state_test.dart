
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleState', () {
    group('constructor', () {
      test('uses the correct default values', () {
        const state = ScheduleState();

        expect(state.status, ScheduleStatus.initial);
        expect(state.selectedMonth, isNull);
        expect(state.schedule, isNull);
        expect(state.availability, isEmpty);
        expect(state.services, isEmpty);
        expect(state.errorMessage, isNull);
        expect(state.operatingHours, isEmpty);
      });

      test('accepts custom values', () {
        final month = DateTime(2026, 10, 1);

        final schedule = DoctorScheduleModel(
          id: 'schedule-1',
          doctorId: 'doctor-1',
          monthStart: month,
          version: 1,
          status: 'published',
          createdBy: 'admin-1',
          publishedAt: DateTime(2026, 9, 25),
          createdAt: DateTime(2026, 9, 20),
          updatedAt: DateTime(2026, 9, 25),
        );

        final availability = [
          ScheduleAvailabilityModel(
            id: 'availability-1',
            scheduleId: 'schedule-1',
            doctorId: 'doctor-1',
            medicalServiceId: 'service-1',
            workDate: DateTime(2026, 10, 5),
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            slotDurationMinutes: 30,
          ),
        ];

        final services = [
          DoctorServiceModel(
            medicalServiceId: 'service-1',
            name: 'Cardiology',
            isActive: true,
          ),
        ];

        final operatingHours = [
          ClinicOperatingHoursModel(
            dayOfWeek: 1,
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            isOpen: true,
          ),
        ];

        final state = ScheduleState(
          status: ScheduleStatus.loaded,
          selectedMonth: month,
          schedule: schedule,
          availability: availability,
          services: services,
          errorMessage: 'Test error',
          operatingHours: operatingHours,
        );

        expect(state.status, ScheduleStatus.loaded);
        expect(state.selectedMonth, month);
        expect(state.schedule, schedule);
        expect(state.availability, availability);
        expect(state.services, services);
        expect(state.errorMessage, 'Test error');
        expect(state.operatingHours, operatingHours);
      });
    });

    group('isPublished', () {
      test('returns true when schedule is published', () {
        final state = ScheduleState(
          schedule: DoctorScheduleModel(
            id: 'schedule-1',
            doctorId: 'doctor-1',
            monthStart: DateTime(2026, 10, 1),
            version: 1,
            status: 'published',
            createdAt: DateTime(2026, 9, 20),
            updatedAt: DateTime(2026, 9, 25),
          ),
        );

        expect(state.isPublished, isTrue);
      });

      test('returns false when schedule is a draft', () {
        final state = ScheduleState(
          schedule: DoctorScheduleModel(
            id: 'schedule-1',
            doctorId: 'doctor-1',
            monthStart: DateTime(2026, 10, 1),
            version: 1,
            status: 'draft',
            createdAt: DateTime(2026, 9, 20),
            updatedAt: DateTime(2026, 9, 25),
          ),
        );

        expect(state.isPublished, isFalse);
      });

      test('returns false when schedule is null', () {
        const state = ScheduleState();

        expect(state.isPublished, isFalse);
      });
    });

    group('isDraft', () {
      test('returns true when schedule is a draft', () {
        final state = ScheduleState(
          schedule: DoctorScheduleModel(
            id: 'schedule-1',
            doctorId: 'doctor-1',
            monthStart: DateTime(2026, 10, 1),
            version: 1,
            status: 'draft',
            createdAt: DateTime(2026, 9, 20),
            updatedAt: DateTime(2026, 9, 25),
          ),
        );

        expect(state.isDraft, isTrue);
      });

      test('returns false when schedule is published', () {
        final state = ScheduleState(
          schedule: DoctorScheduleModel(
            id: 'schedule-1',
            doctorId: 'doctor-1',
            monthStart: DateTime(2026, 10, 1),
            version: 1,
            status: 'published',
            createdAt: DateTime(2026, 9, 20),
            updatedAt: DateTime(2026, 9, 25),
          ),
        );

        expect(state.isDraft, isFalse);
      });

      test('returns false when schedule is null', () {
        const state = ScheduleState();

        expect(state.isDraft, isFalse);
      });
    });

    group('copyWith', () {
      test('updates the provided fields and preserves the others', () {
        final original = ScheduleState(
          status: ScheduleStatus.loaded,
          selectedMonth: DateTime(2026, 10, 1),
          errorMessage: 'Previous error',
        );

        final updated = original.copyWith(
          status: ScheduleStatus.saving,
          errorMessage: 'New error',
        );

        expect(updated.status, ScheduleStatus.saving);
        expect(updated.selectedMonth, original.selectedMonth);
        expect(updated.errorMessage, 'New error');
        expect(updated.schedule, original.schedule);
        expect(updated.availability, original.availability);
        expect(updated.services, original.services);
        expect(updated.operatingHours, original.operatingHours);
      });

      test('clears the error when clearError is true', () {
        final original = ScheduleState(
          errorMessage: 'Previous error',
        );

        final updated = original.copyWith(clearError: true);

        expect(updated.errorMessage, isNull);
      });

      test('clears the schedule when clearSchedule is true', () {
        final original = ScheduleState(
          schedule: DoctorScheduleModel(
            id: 'schedule-1',
            doctorId: 'doctor-1',
            monthStart: DateTime(2026, 10, 1),
            version: 1,
            status: 'published',
            createdAt: DateTime(2026, 9, 20),
            updatedAt: DateTime(2026, 9, 25),
          ),
        );

        final updated = original.copyWith(clearSchedule: true);

        expect(updated.schedule, isNull);
        expect(updated.isPublished, isFalse);
      });

      test('updates availability, services and operating hours', () {
        final availability = [
          ScheduleAvailabilityModel(
            id: 'availability-1',
            scheduleId: 'schedule-1',
            doctorId: 'doctor-1',
            medicalServiceId: 'service-1',
            workDate: DateTime(2026, 10, 5),
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            slotDurationMinutes: 30,
          ),
        ];

        final services = [
          DoctorServiceModel(
            medicalServiceId: 'service-1',
            name: 'Cardiology',
            isActive: true,
          ),
        ];

        final operatingHours = [
          ClinicOperatingHoursModel(
            dayOfWeek: 1,
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            isOpen: true,
          ),
        ];

        final updated = const ScheduleState().copyWith(
          availability: availability,
          services: services,
          operatingHours: operatingHours,
        );

        expect(updated.availability, availability);
        expect(updated.services, services);
        expect(updated.operatingHours, operatingHours);
      });

      test('does not modify the original state', () {
        const original = ScheduleState();

        final updated = original.copyWith(
          status: ScheduleStatus.loaded,
        );

        expect(original.status, ScheduleStatus.initial);
        expect(updated.status, ScheduleStatus.loaded);
      });
    });

    group('Equatable', () {
      test('states with the same values are equal', () {
        final first = ScheduleState(
          status: ScheduleStatus.loaded,
          selectedMonth: DateTime(2026, 10, 1),
          errorMessage: 'Error',
        );

        final second = ScheduleState(
          status: ScheduleStatus.loaded,
          selectedMonth: DateTime(2026, 10, 1),
          errorMessage: 'Error',
        );

        expect(first, second);
        expect(first.hashCode, second.hashCode);
      });

      test('states with different values are not equal', () {
        const first = ScheduleState(
          status: ScheduleStatus.initial,
        );

        const second = ScheduleState(
          status: ScheduleStatus.loaded,
        );

        expect(first, isNot(second));
      });

      test('props contains all state fields', () {
        const state = ScheduleState();

        expect(state.props, [
          ScheduleStatus.initial,
          null,
          null,
          const <ScheduleAvailabilityModel>[],
          const <DoctorServiceModel>[],
          null,
          const <ClinicOperatingHoursModel>[],
        ]);
      });
    });
  });
}
