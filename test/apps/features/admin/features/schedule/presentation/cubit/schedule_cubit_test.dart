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
  final fixedToday = DateTime(2026, 10, 5);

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

  final dialogResult = <String, dynamic>{
    'medical_service_id': 'service-1',
    'shift': 'morning',
    'start_time': '08:00:00',
    'end_time': '12:00:00',
    'slot_duration_minutes': 30,
  };

  ScheduleState draftState({
    List<ScheduleAvailabilityModel>? draftRows,
    bool hasUnsavedChanges = false,
  }) {
    return ScheduleState(
      status: ScheduleStatus.loaded,
      selectedMonth: month,
      schedule: schedule,
      services: services,
      operatingHours: operatingHours,
      draftRows: draftRows ?? [],
      hasUnsavedChanges: hasUnsavedChanges,
    );
  }

  ScheduleState publishedState({
    List<ScheduleAvailabilityModel>? availabilityRows,
  }) {
    return ScheduleState(
      status: ScheduleStatus.loaded,
      selectedMonth: month,
      schedule: publishedSchedule,
      availability: availabilityRows ?? [availability],
      services: services,
      operatingHours: operatingHours,
    );
  }

  setUp(() {
    repository = MockScheduleRepository();

    // Keep all date-dependent tests deterministic.
    cubit = ScheduleCubit(repository, now: () => fixedToday);
  });

  tearDown(() async {
    await cubit.close();
  });

  void stubSuccessfulLoad({
    DoctorScheduleModel? scheduleResult,
    List<ScheduleAvailabilityModel> availabilityResult = const [],
  }) {
    when(
      () => repository.getDoctorServices('doctor-1'),
    ).thenAnswer((_) async => services);

    when(
      () => repository.getScheduleForMonth(doctorId: 'doctor-1', month: month),
    ).thenAnswer((_) async => scheduleResult);

    when(
      () => repository.getClinicOperatingHours(),
    ).thenAnswer((_) async => operatingHours);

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
              .having((s) => s.selectedMonth, 'selectedMonth', month),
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
        act: (cubit) => cubit.loadMonth(doctorId: 'doctor-1', month: month),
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
          verifyNever(() => repository.getAvailabilityForSchedule(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'emits failure when loading fails',
        setUp: () {
          when(
            () => repository.getDoctorServices('doctor-1'),
          ).thenThrow(Exception('Database error'));
        },
        build: () => cubit,
        act: (cubit) => cubit.loadMonth(doctorId: 'doctor-1', month: month),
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

    group('prepareAddAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'returns services and shifts for today',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          final options = cubit.prepareAddAvailability(fixedToday);

          expect(options, isNotNull);
          expect(options!.services, services);
          expect(options.shifts, operatingHours);
        },
        expect: () => [],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns services and shifts for a future date',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          final options = cubit.prepareAddAvailability(DateTime(2026, 10, 12));

          expect(options, isNotNull);
          expect(options!.services, services);
          expect(options.shifts, operatingHours);
        },
        expect: () => [],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'rejects a past date',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          final options = cubit.prepareAddAvailability(DateTime(2026, 10, 4));

          expect(options, isNull);
        },
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns null when selected month is missing',
        build: () => cubit,
        act: (cubit) {
          expect(cubit.prepareAddAvailability(DateTime(2026, 10, 5)), isNull);
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.failure,
          ),
        ],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns null when date belongs to another month',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          expect(cubit.prepareAddAvailability(DateTime(2026, 11, 5)), isNull);
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.failure,
          ),
        ],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns null when date already has availability',
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) {
          expect(cubit.prepareAddAvailability(DateTime(2026, 10, 5)), isNull);
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.failure,
          ),
        ],
      );
    });

    group('prepareEditAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'returns edit options for an existing published availability',
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) {
          final options = cubit.prepareEditAvailability(availability);

          expect(options, isNotNull);
          expect(options!.availabilityId, 'availability-1');
          expect(options.services, services);
          expect(options.shifts, operatingHours);
          expect(options.selectedServiceId, 'service-1');
          expect(options.selectedShift, 'morning');
        },
        expect: () => [],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns null when schedule is not published',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          expect(cubit.prepareEditAvailability(availability), isNull);
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.failure,
          ),
        ],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'returns null when availability does not exist in state',
        build: () => cubit,
        seed: () => publishedState(availabilityRows: []),
        act: (cubit) {
          expect(cubit.prepareEditAvailability(availability), isNull);
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.failure,
          ),
        ],
      );
    });

    group('addAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'rejects adding availability for a past date',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) async {
          final added = await cubit.addAvailability(
            doctorId: 'doctor-1',
            date: DateTime(2026, 10, 4),
            result: dialogResult,
          );

          expect(added, isFalse);
        },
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
        'adds a row to draft without calling repository',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) async {
          final added = await cubit.addAvailability(
            doctorId: 'doctor-1',
            date: DateTime(2026, 10, 5),
            result: dialogResult,
          );

          expect(added, isTrue);
        },
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loaded)
              .having((s) => s.draftRows, 'draftRows', hasLength(1))
              .having((s) => s.hasUnsavedChanges, 'hasUnsavedChanges', isTrue),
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
        'adds availability directly when schedule is published',
        setUp: () {
          stubSuccessfulLoad(
            scheduleResult: publishedSchedule,
            availabilityResult: [availability],
          );

          when(
            () => repository.addPublishedAvailability(
              scheduleId: 'schedule-1',
              doctorId: 'doctor-1',
              medicalServiceId: 'service-1',
              workDate: DateTime(2026, 10, 6),
              shift: 'morning',
              startTime: '08:00:00',
              endTime: '12:00:00',
              slotDurationMinutes: 30,
            ),
          ).thenAnswer((_) async => 'availability-2');
        },
        build: () => cubit,
        seed: () => publishedState(availabilityRows: []),
        act: (cubit) async {
          await cubit.addAvailability(
            doctorId: 'doctor-1',
            date: DateTime(2026, 10, 6),
            result: dialogResult,
          );
        },
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.saving,
          ),
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.loading,
          ),
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.loaded,
          ),
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.success,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.addPublishedAvailability(
              scheduleId: 'schedule-1',
              doctorId: 'doctor-1',
              medicalServiceId: 'service-1',
              workDate: DateTime(2026, 10, 6),
              shift: 'morning',
              startTime: '08:00:00',
              endTime: '12:00:00',
              slotDurationMinutes: 30,
            ),
          ).called(1);
        },
      );
    });

    group('addDraftRow', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'rejects adding a draft row for a past date',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          final pastRow = ScheduleAvailabilityModel(
            medicalServiceId: 'service-1',
            workDate: DateTime(2026, 10, 4),
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            slotDurationMinutes: 30,
          );

          expect(cubit.addDraftRow(pastRow), isFalse);
        },
        expect: () => [],
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'accepts adding a draft row for today',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) {
          final todayRow = ScheduleAvailabilityModel(
            medicalServiceId: 'service-1',
            workDate: fixedToday,
            shift: 'morning',
            startTime: '08:00:00',
            endTime: '12:00:00',
            slotDurationMinutes: 30,
          );

          expect(cubit.addDraftRow(todayRow), isTrue);
        },
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loaded)
              .having((s) => s.draftRows, 'draftRows', hasLength(1)),
        ],
      );
    });

    group('saveDraft', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not save when duplicate dates exist',
        build: () => cubit,
        seed: () => draftState(
          draftRows: [
            availability,
            ScheduleAvailabilityModel(
              id: 'availability-2',
              scheduleId: 'schedule-1',
              doctorId: 'doctor-1',
              medicalServiceId: 'service-1',
              workDate: DateTime(2026, 10, 5),
              shift: 'evening',
              startTime: '16:00:00',
              endTime: '20:00:00',
              slotDurationMinutes: 30,
            ),
          ],
        ),
        act: (cubit) => cubit.saveDraft(doctorId: 'doctor-1'),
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
        seed: () => ScheduleState(
          status: ScheduleStatus.loaded,
          selectedMonth: month,
          schedule: publishedSchedule,
          draftRows: [availability],
        ),
        act: (cubit) => cubit.saveDraft(doctorId: 'doctor-1'),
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
        seed: () => draftState(draftRows: [availability]),
        act: (cubit) => cubit.saveDraft(doctorId: 'doctor-1'),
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
        seed: () => ScheduleState(selectedMonth: month),
        act: (cubit) =>
            cubit.publishSchedule(doctorId: 'doctor-1', month: month),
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
        seed: () => ScheduleState(selectedMonth: month, schedule: schedule),
        act: (cubit) =>
            cubit.publishSchedule(doctorId: 'doctor-1', month: month),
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
          when(
            () => repository.publishSchedule('schedule-1'),
          ).thenThrow(Exception('Publish failed'));
        },
        build: () => cubit,
        seed: () => ScheduleState(
          selectedMonth: month,
          schedule: schedule,
          availability: [availability],
        ),
        act: (cubit) =>
            cubit.publishSchedule(doctorId: 'doctor-1', month: month),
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

    group('updateAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'delegates update to updatePublishedAvailability',
        setUp: () {
          when(
            () => repository.updatePublishedAvailability(
              availabilityId: 'availability-1',
              medicalServiceId: 'service-1',
              workDate: DateTime(2026, 10, 5),
              shift: 'morning',
              startTime: '09:00:00',
              endTime: '13:00:00',
              slotDurationMinutes: 30,
            ),
          ).thenThrow(Exception('Update failed'));
        },
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) => cubit.updateAvailability(
          doctorId: 'doctor-1',
          row: availability,
          result: {
            ...dialogResult,
            'start_time': '09:00:00',
            'end_time': '13:00:00',
          },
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
        verify: (_) {
          verify(
            () => repository.updatePublishedAvailability(
              availabilityId: 'availability-1',
              medicalServiceId: 'service-1',
              workDate: DateTime(2026, 10, 5),
              shift: 'morning',
              startTime: '09:00:00',
              endTime: '13:00:00',
              slotDurationMinutes: 30,
            ),
          ).called(1);
        },
      );
    });

    group('updatePublishedAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not update when schedule is not published',
        build: () => cubit,
        seed: () => draftState(),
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
        seed: () => ScheduleState(
          status: ScheduleStatus.loaded,
          schedule: publishedSchedule,
          availability: [availability],
          services: services,
        ),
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
        'rejects adding published availability for a past date',
        build: () => cubit,
        seed: () => publishedState(availabilityRows: []),
        act: (cubit) => cubit.addPublishedAvailability(
          doctorId: 'doctor-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 4),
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
        'does not add when schedule is not published',
        build: () => cubit,
        seed: () => draftState(),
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
        seed: () => ScheduleState(
          status: ScheduleStatus.loaded,
          schedule: publishedSchedule,
          availability: [],
          services: services,
        ),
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

    group('deletePublishedAvailability', () {
      blocTest<ScheduleCubit, ScheduleState>(
        'does not delete when schedule is not published',
        build: () => cubit,
        seed: () => draftState(),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.deletePublishedAvailability(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not delete when selected month is missing',
        build: () => cubit,
        seed: () => ScheduleState(
          status: ScheduleStatus.loaded,
          schedule: publishedSchedule,
          availability: [availability],
          services: services,
        ),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.deletePublishedAvailability(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not delete when availability ID is missing',
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: '',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.deletePublishedAvailability(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'does not delete when availability does not exist in current state',
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'unknown-availability',
        ),
        expect: () => [
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verifyNever(() => repository.deletePublishedAvailability(any()));
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'deletes published availability and reloads the month',
        setUp: () {
          stubSuccessfulLoad(
            scheduleResult: publishedSchedule,
            availabilityResult: [],
          );

          when(
            () => repository.deletePublishedAvailability('availability-1'),
          ).thenAnswer((_) async {});
        },
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.deleting,
          ),
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.loading,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.loaded)
              .having((s) => s.availability, 'availability', isEmpty),
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.success,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.deletePublishedAvailability('availability-1'),
          ).called(1);

          verify(() => repository.getDoctorServices('doctor-1')).called(1);

          verify(
            () => repository.getAvailabilityForSchedule('schedule-1'),
          ).called(1);
        },
      );

      blocTest<ScheduleCubit, ScheduleState>(
        'emits failure when deletion fails because of a database constraint',
        setUp: () {
          when(
            () => repository.deletePublishedAvailability('availability-1'),
          ).thenThrow(Exception('Foreign key constraint violation'));
        },
        build: () => cubit,
        seed: () => publishedState(),
        act: (cubit) => cubit.deletePublishedAvailability(
          doctorId: 'doctor-1',
          availabilityId: 'availability-1',
        ),
        expect: () => [
          isA<ScheduleState>().having(
            (s) => s.status,
            'status',
            ScheduleStatus.deleting,
          ),
          isA<ScheduleState>()
              .having((s) => s.status, 'status', ScheduleStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', isNotNull),
        ],
        verify: (_) {
          verify(
            () => repository.deletePublishedAvailability('availability-1'),
          ).called(1);

          verifyNever(() => repository.getDoctorServices(any()));
        },
      );
    });
  });
}
