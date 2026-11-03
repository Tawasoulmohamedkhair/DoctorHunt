
import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/repository/schedule_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScheduleRepository extends Mock implements ScheduleRepository {}

void main() {
  late MockScheduleRepository repository;
  late ScheduleCubit cubit;

  final month = DateTime(2026, 10, 1);

  final schedule = DoctorScheduleModel(
    id: 'schedule-1',
    doctorId: 'doctor-1',
    monthStart: month,
    version: 1,
    status: 'draft',
    createdAt: DateTime(2026, 9, 20),
    updatedAt: DateTime(2026, 9, 25),
  );

  final publishedSchedule = DoctorScheduleModel(
    id: 'schedule-1',
    doctorId: 'doctor-1',
    monthStart: month,
    version: 1,
    status: 'published',
    createdAt: DateTime(2026, 9, 20),
    updatedAt: DateTime(2026, 9, 25),
  );

  final availability = ScheduleAvailabilityModel(
    id: 'availability-1',
    scheduleId: 'schedule-1',
    doctorId: 'doctor-1',
    medicalServiceId: 'service-1',
    workDate: DateTime(2026, 10, 5),
    shift: 'morning',
    startTime: '08:00:00',
    endTime: '12:00:00',
    slotDurationMinutes: 30,
  );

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

  setUp(() {
    repository = MockScheduleRepository();
    cubit = ScheduleCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  void stubSuccessfulLoad({
    DoctorScheduleModel? scheduleResult,
    List<ScheduleAvailabilityModel> availabilityResult = const [],
  }) {
    when(() => repository.getDoctorServices('doctor-1'))
        .thenAnswer((_) async => services);

    when(
      () => repository.getScheduleForMonth(
        doctorId: 'doctor-1',
        month: month,
      ),
    ).thenAnswer((_) async => scheduleResult);

    when(() => repository.getClinicOperatingHours())
        .thenAnswer((_) async => operatingHours);

    when(
      () => repository.getAvailabilityForSchedule('schedule-1'),
    ).thenAnswer((_) async => availabilityResult);
  }

  group('ScheduleCubit', () {
    test('initial state is correct', () {
      expect(cubit.state, const ScheduleState());
    });

    group('loadMonth', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'emits loading and loaded when schedule exists',
        setUp: () {
          stubSuccessfulLoad(
            scheduleResult: schedule,
            availabilityResult: [availability],
          );
        },
        build: () => cubit,
        act: (cubit) => cubit.loadMonth(
          doctorId: 'doctor-1',
          month: DateTime(2026, 10, 15),
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loading)
              .having(
                (s) => s.selectedMonth,
                'selectedMonth',
                month,
              ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loaded)
              .having((s) => s.schedule, 'schedule', schedule)
              .having((s) => s.availability, 'availability', [availability])
              .having((s) => s.services, 'services', services)
              .having(
                (s) => s.operatingHours,
                'operatingHours',
                operatingHours,
              ),
        ],
        verify: (_) {
          verify(() => repository.getDoctorServices('doctor-1')).called(1);
          verify(
            () => repository.getScheduleForMonth(
              doctorId: 'doctor-1',
              month: month,
            ),
          ).called(1);
          verify(() => repository.getClinicOperatingHours()).called(1);
          verify(
            () => repository.getAvailabilityForSchedule('schedule-1'),
          ).called(1);
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'loads successfully when no schedule exists',
        setUp: () {
          stubSuccessfulLoad();
        },
        build: () => cubit,
        act: (cubit) => cubit.loadMonth(
          doctorId: 'doctor-1',
          month: month,
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.loading,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loaded)
              .having((s) => s.schedule, 'schedule', isNull)
              .having((s) => s.availability, 'availability', isEmpty),
        ],
        verify: (_) {
          verifyNever(
            () => repository.getAvailabilityForSchedule(any()),
          );
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'emits failure when loading fails',
        setUp: () {
          when(() => repository.getDoctorServices('doctor-1'))
              .thenThrow(Exception('Database error'));
        },
        build: () => cubit,
        act: (cubit) => cubit.loadMonth(
          doctorId: 'doctor-1',
          month: month,
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.loading,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );
    });

    group('saveDraft', () {
      final rows = [
        {
          'id': 'availability-1',
          'schedule_id': 'schedule-1',
          'doctor_id': 'doctor-1',
          'medical_service_id': 'service-1',
          'work_date': '2026-10-05',
          'shift': 'morning',
          'start_time': '08:00:00',
          'end_time': '12:00:00',
          'slot_duration_minutes': 30,
        },
      ];

      blocTest<ScheduleCubit, ScheduleState>(
        'does not save when duplicate dates exist',
        build: () => cubit,
        act: (cubit) => cubit.saveDraft(
          doctorId: 'doctor-1',
          month: month,
          availabilityRows: [
            rows.first,
            {
              ...rows.first,
              'id': 'availability-2',
              'shift': 'evening',
            },
          ],
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(
            () => repository.saveDraft(
              doctorId: any(named: 'doctorId'),
              month: any(named: 'month'),
              availabilityRows: any(named: 'availabilityRows'),
            ),
          );
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not save when current schedule is published',
        build: () => cubit,
        seed: () => ScheduleState(schedule: publishedSchedule),
        act: (cubit) => cubit.saveDraft(
          doctorId: 'doctor-1',
          month: month,
          availabilityRows: rows,
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(
            () => repository.saveDraft(
              doctorId: any(named: 'doctorId'),
              month: any(named: 'month'),
              availabilityRows: any(named: 'availabilityRows'),
            ),
          );
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'emits failure when saving draft throws',
        setUp: () {
          when(
            () => repository.saveDraft(
              doctorId: 'doctor-1',
              month: month,
              availabilityRows: any(named: 'availabilityRows'),
            ),
          ).thenThrow(Exception('Save failed'));
        },
        build: () => cubit,
        act: (cubit) => cubit.saveDraft(
          doctorId: 'doctor-1',
          month: month,
          availabilityRows: rows,
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.saving,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );
    });

    group('publishSchedule', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not publish when schedule is missing',
        build: () => cubit,
        act: (cubit) => cubit.publishSchedule(
          doctorId: 'doctor-1',
          month: month,
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.publishSchedule(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not publish when availability is empty',
        build: () => cubit,
        seed: () => ScheduleState(schedule: schedule),
        act: (cubit) => cubit.publishSchedule(
          doctorId: 'doctor-1',
          month: month,
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.publishSchedule(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'emits failure when publishing throws',
        setUp: () {
          stubSuccessfulLoad(
            scheduleResult: publishedSchedule,
            availabilityResult: [availability],
          );

          when(() => repository.publishSchedule('schedule-1'))
              .thenThrow(Exception('Publish failed'));
        },
        build: () => cubit,
        seed: () => ScheduleState(
          schedule: schedule,
          availability: [availability],
        ),
        act: (cubit) => cubit.publishSchedule(
          doctorId: 'doctor-1',
          month: month,
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.publishing,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );
    });

    group('updatePublishedAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not update when schedule is not published',
        build: () => cubit,
        act: (cubit) => cubit.updatePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 5),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(
            () => repository.updatePublishedAvailability(
              availabilityId: any(named: 'availabilityId'),
              medicalServiceId: any(named: 'medicalServiceId'),
              workDate: any(named: 'workDate'),
              shift: any(named: 'shift'),
              startTime: any(named: 'startTime'),
              endTime: any(named: 'endTime'),
              slotDurationMinutes: any(named: 'slotDurationMinutes'),
            ),
          );
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not update when selected month is missing',
        build: () => cubit,
        seed: () => ScheduleState(schedule: publishedSchedule),
        act: (cubit) => cubit.updatePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 5),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );
    });

    group('addPublishedAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not add when schedule is not published',
        build: () => cubit,
        act: (cubit) => cubit.addPublishedAvailability(
          doctorId: 'doctor-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 5),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(
            () => repository.addPublishedAvailability(
              scheduleId: any(named: 'scheduleId'),
              doctorId: any(named: 'doctorId'),
              medicalServiceId: any(named: 'medicalServiceId'),
              workDate: any(named: 'workDate'),
              shift: any(named: 'shift'),
              startTime: any(named: 'startTime'),
              endTime: any(named: 'endTime'),
              slotDurationMinutes: any(named: 'slotDurationMinutes'),
            ),
          );
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not add when selected month is missing',
        build: () => cubit,
        seed: () => ScheduleState(schedule: publishedSchedule),
        act: (cubit) => cubit.addPublishedAvailability(
          doctorId: 'doctor-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 5),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );
    });
  });
}
