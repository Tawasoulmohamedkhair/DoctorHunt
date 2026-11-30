import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMonthlyScheduleRepository extends Mock
    implements MonthlyScheduleRepository {}

void main() {
  late MockMonthlyScheduleRepository repository;

  final november = DateTime(2026, 11, 1);
  final december = DateTime(2026, 12, 1);
  final october = DateTime(2026, 10, 1);

  final doctor = MonthlyDoctorSchedule(
    doctorId: 'doctor-1',
    doctorName: 'Ahmed',
    isActive: true,
    scheduleId: 'schedule-1',
    scheduleStatus: 'published',
    scheduleVersion: 1,
    availability: const [],
  );

  final doctors = [doctor];

  setUp(() {
    repository = MockMonthlyScheduleRepository();
  });

  group('MonthlyScheduleCubit', () {
    test('initial state is correct', () {
      final cubit = MonthlyScheduleCubit(repository);

      expect(cubit.state.status, MonthlyScheduleStatus.initial);
      expect(cubit.state.selectedMonth, isNull);
      expect(cubit.state.doctors, isEmpty);
      expect(cubit.state.errorCode, isNull);

      cubit.close();
    });

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'emits loading then success when loading a month succeeds',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) => cubit.loadMonth(DateTime(2026, 11, 15)),
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', november)
            .having((state) => state.doctors, 'doctors', isEmpty)
            .having((state) => state.errorCode, 'errorCode', isNull),

        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.success,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', november)
            .having((state) => state.doctors, 'doctors', doctors)
            .having((state) => state.errorCode, 'errorCode', isNull),
      ],
      verify: (_) {
        verify(() => repository.getMonthlySchedule(month: november)).called(1);
      },
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'emits loading then failure when repository returns an error',
      build: () {
        when(() => repository.getMonthlySchedule(month: november)).thenAnswer(
          (_) async => AppError(
            AppFailure(
              code: AppErrorCode.network,
              cause: Exception('Network error'),
              stackTrace: StackTrace.current,
            ),
          ),
        );

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) => cubit.loadMonth(november),
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.errorCode, 'errorCode', isNull),

        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.failure,
            )
            .having(
              (state) => state.errorCode,
              'errorCode',
              AppErrorCode.network,
            ),
      ],
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'normalizes the selected month to the first day',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) => cubit.loadMonth(DateTime(2026, 11, 25)),
      expect: () => [
        isA<MonthlyScheduleState>().having(
          (state) => state.selectedMonth,
          'selectedMonth',
          november,
        ),
        isA<MonthlyScheduleState>().having(
          (state) => state.selectedMonth,
          'selectedMonth',
          november,
        ),
      ],
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'loads the previous month',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        when(
          () => repository.getMonthlySchedule(month: october),
        ).thenAnswer((_) async => AppSuccess(doctors));

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadMonth(november);
        await cubit.previousMonth();
      },
      skip: 2,
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', october),
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.success,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', october),
      ],
      verify: (_) {
        verify(() => repository.getMonthlySchedule(month: october)).called(1);
      },
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'loads the next month',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        when(
          () => repository.getMonthlySchedule(month: december),
        ).thenAnswer((_) async => AppSuccess(doctors));

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadMonth(november);
        await cubit.nextMonth();
      },
      skip: 2,
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', december),
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.success,
            )
            .having((state) => state.selectedMonth, 'selectedMonth', december),
      ],
      verify: (_) {
        verify(() => repository.getMonthlySchedule(month: december)).called(1);
      },
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'retry preserves existing doctors while loading',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadMonth(november);
        await cubit.retry();
      },
      skip: 2,
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.doctors, 'doctors', doctors),
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.success,
            )
            .having((state) => state.doctors, 'doctors', doctors),
      ],
      verify: (_) {
        verify(() => repository.getMonthlySchedule(month: november)).called(2);
      },
    );

    blocTest<MonthlyScheduleCubit, MonthlyScheduleState>(
      'retry preserves existing doctors when the retry fails',
      build: () {
        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) async => AppSuccess(doctors));

        when(() => repository.getMonthlySchedule(month: december)).thenAnswer(
          (_) async => AppError(
            AppFailure(
              code: AppErrorCode.network,
              cause: Exception('Network error'),
              stackTrace: StackTrace.current,
            ),
          ),
        );

        return MonthlyScheduleCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadMonth(november);
        await cubit.loadMonth(december, preserveDoctors: true);
      },
      skip: 2,
      expect: () => [
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.loading,
            )
            .having((state) => state.doctors, 'doctors', doctors),
        isA<MonthlyScheduleState>()
            .having(
              (state) => state.status,
              'status',
              MonthlyScheduleStatus.failure,
            )
            .having((state) => state.doctors, 'doctors', doctors)
            .having(
              (state) => state.errorCode,
              'errorCode',
              AppErrorCode.network,
            ),
      ],
    );

    test(
      'ignores an older request when a newer request completes first',
      () async {
        final oldRequest = Completer<AppResult<List<MonthlyDoctorSchedule>>>();
        final newRequest = Completer<AppResult<List<MonthlyDoctorSchedule>>>();

        when(
          () => repository.getMonthlySchedule(month: november),
        ).thenAnswer((_) => oldRequest.future);

        when(
          () => repository.getMonthlySchedule(month: december),
        ).thenAnswer((_) => newRequest.future);

        final cubit = MonthlyScheduleCubit(repository);
        final emittedStates = <MonthlyScheduleState>[];

        final subscription = cubit.stream.listen(emittedStates.add);

        final firstCall = cubit.loadMonth(november);
        final secondCall = cubit.loadMonth(december);

        newRequest.complete(AppSuccess(doctors));
        await secondCall;

        oldRequest.complete(AppSuccess(const []));
        await firstCall;

        expect(cubit.state.status, MonthlyScheduleStatus.success);
        expect(cubit.state.selectedMonth, december);
        expect(cubit.state.doctors, doctors);

        expect(
          emittedStates.where(
            (state) =>
                state.selectedMonth == november &&
                state.status == MonthlyScheduleStatus.success,
          ),
          isEmpty,
        );

        await subscription.cancel();
        await cubit.close();
      },
    );

    test('does not emit a result after the cubit is closed', () async {
      final request = Completer<AppResult<List<MonthlyDoctorSchedule>>>();

      when(
        () => repository.getMonthlySchedule(month: november),
      ).thenAnswer((_) => request.future);

      final cubit = MonthlyScheduleCubit(repository);

      final emittedStates = <MonthlyScheduleState>[];
      final firstEmission = Completer<MonthlyScheduleState>();

      final subscription = cubit.stream.listen((state) {
        emittedStates.add(state);

        if (!firstEmission.isCompleted) {
          firstEmission.complete(state);
        }
      });

      // Start loading.
      final loadFuture = cubit.loadMonth(november);

      // Wait until the loading state is actually received.
      final loadingState = await firstEmission.future;

      expect(loadingState.status, MonthlyScheduleStatus.loading);
      expect(emittedStates, hasLength(1));

      // Close the cubit while the repository request is pending.
      await cubit.close();

      // Complete the request after closing the cubit.
      request.complete(AppSuccess(doctors));

      await loadFuture;

      // No success or failure state should be emitted after closing.
      expect(emittedStates, hasLength(1));
      expect(emittedStates.last.status, MonthlyScheduleStatus.loading);

      await subscription.cancel();
    });
  });
}
