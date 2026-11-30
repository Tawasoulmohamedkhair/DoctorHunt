
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MonthlyScheduleState', () {
    test('has correct default values', () {
      const state = MonthlyScheduleState();

      expect(state.status, MonthlyScheduleStatus.initial);
      expect(state.selectedMonth, isNull);
      expect(state.doctors, isEmpty);
      expect(state.errorCode, isNull);
    });

    test('stores the provided values', () {
      final month = DateTime(2026, 11, 1);

      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: const [],
      );

      final state = MonthlyScheduleState(
        status: MonthlyScheduleStatus.success,
        selectedMonth: month,
        doctors: [doctor],
        errorCode: AppErrorCode.network,
      );

      expect(state.status, MonthlyScheduleStatus.success);
      expect(state.selectedMonth, month);
      expect(state.doctors, [doctor]);
      expect(state.errorCode, AppErrorCode.network);
    });

    test('copyWith updates the provided values', () {
      const state = MonthlyScheduleState();

      final month = DateTime(2026, 11, 1);

      final updatedState = state.copyWith(
        status: MonthlyScheduleStatus.success,
        selectedMonth: month,
        errorCode: AppErrorCode.network,
      );

      expect(updatedState.status, MonthlyScheduleStatus.success);
      expect(updatedState.selectedMonth, month);
      expect(updatedState.errorCode, AppErrorCode.network);
    });

    test('copyWith preserves existing values when arguments are omitted', () {
      final month = DateTime(2026, 11, 1);

      final state = MonthlyScheduleState(
        status: MonthlyScheduleStatus.failure,
        selectedMonth: month,
        errorCode: AppErrorCode.network,
      );

      final updatedState = state.copyWith(
        status: MonthlyScheduleStatus.loading,
      );

      expect(updatedState.status, MonthlyScheduleStatus.loading);
      expect(updatedState.selectedMonth, month);
      expect(updatedState.errorCode, AppErrorCode.network);
    });

    test('clearError removes the existing error code', () {
      final state = MonthlyScheduleState(
        errorCode: AppErrorCode.network,
      );

      final updatedState = state.copyWith(clearError: true);

      expect(updatedState.errorCode, isNull);
    });

    test('clearDoctors removes the existing doctors', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: const [],
      );

      final state = MonthlyScheduleState(
        doctors: [doctor],
      );

      final updatedState = state.copyWith(clearDoctors: true);

      expect(updatedState.doctors, isEmpty);
    });

    test('clear flags take priority over provided values', () {
      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: 'published',
        scheduleVersion: 1,
        availability: const [],
      );

      final state = MonthlyScheduleState(
        doctors: [doctor],
        errorCode: AppErrorCode.network,
      );

      final updatedState = state.copyWith(
        doctors: [doctor],
        errorCode: AppErrorCode.database,
        clearDoctors: true,
        clearError: true,
      );

      expect(updatedState.doctors, isEmpty);
      expect(updatedState.errorCode, isNull);
    });

    test('states with equal properties are equal', () {
      final first = MonthlyScheduleState(
        status: MonthlyScheduleStatus.success,
        selectedMonth: DateTime(2026, 11, 1),
        errorCode: AppErrorCode.network,
      );

      final second = MonthlyScheduleState(
        status: MonthlyScheduleStatus.success,
        selectedMonth: DateTime(2026, 11, 1),
        errorCode: AppErrorCode.network,
      );

      expect(first, equals(second));
      expect(first.hashCode, second.hashCode);
    });

    test('states with different properties are not equal', () {
      const first = MonthlyScheduleState(
        status: MonthlyScheduleStatus.initial,
      );

      const second = MonthlyScheduleState(
        status: MonthlyScheduleStatus.loading,
      );

      expect(first, isNot(equals(second)));
    });
  });
}
