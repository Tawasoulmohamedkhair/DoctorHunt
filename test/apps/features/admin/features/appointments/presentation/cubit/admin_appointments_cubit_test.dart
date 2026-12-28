import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminAppointmentRepository extends Mock
    implements AdminAppointmentRepository {}

void main() {
  late MockAdminAppointmentRepository repository;

  final appointments = <AdminAppointmentDetailsModel>[
    const AdminAppointmentDetailsModel(
      id: 'appointment-1',
      status: 'upcoming',
      patient: PatientDetailsModel(
        fullName: 'Patient One',
        email: 'patient1@example.com',
        phone: '123456789',
      ),
      doctor: DoctorDetailsModel(
        fullName: 'Doctor One',
        specialtyName: 'Cardiology',
      ),
      availability: AppointmentAvailabilityModel(
        workDate: '2026-11-15',
        shift: 'morning',
        startTime: '09:00:00',
        endTime: '12:00:00',
      ),
    ),
    const AdminAppointmentDetailsModel(
      id: 'appointment-2',
      status: 'completed',
      patient: PatientDetailsModel(
        fullName: 'Patient Two',
        email: 'patient2@example.com',
        phone: '987654321',
      ),
      doctor: DoctorDetailsModel(
        fullName: 'Doctor Two',
        specialtyName: 'Dermatology',
      ),
      availability: AppointmentAvailabilityModel(
        workDate: '2026-11-16',
        shift: 'evening',
        startTime: '16:00:00',
        endTime: '19:00:00',
      ),
    ),
  ];

  setUp(() {
    repository = MockAdminAppointmentRepository();
  });

  group('AdminAppointmentsCubit', () {
    group('getAdminAppointments', () {
      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'emits loading and loaded when appointments are fetched successfully',
        build: () {
          when(
            () => repository.getAdminAppointments(),
          ).thenAnswer((_) async => appointments);

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.getAdminAppointments(),
        expect: () => [
          isA<AdminAppointmentsLoading>(),
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having((state) => state.actionError, 'action error', isNull)
              .having((state) => state.actionSuccess, 'action success', isNull),
        ],
        verify: (_) {
          verify(() => repository.getAdminAppointments()).called(1);
        },
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'emits loading and error when fetching appointments fails',
        build: () {
          when(
            () => repository.getAdminAppointments(),
          ).thenThrow(Exception('Failed to load appointments'));

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.getAdminAppointments(),
        expect: () => [
          isA<AdminAppointmentsLoading>(),
          isA<AdminAppointmentsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
        verify: (_) {
          verify(() => repository.getAdminAppointments()).called(1);
        },
      );
    });

    group('cancelAppointment', () {
      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'cancels appointment and emits success message',
        build: () {
          when(
            () => repository.cancelAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointments(),
          ).thenAnswer((_) async => appointments);

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having(
                (state) => state.actionSuccess,
                'action success',
                isNotNull,
              )
              .having((state) => state.actionError, 'action error', isNull),
        ],
        verify: (_) {
          verify(() => repository.cancelAppointment('appointment-1')).called(1);

          verify(() => repository.getAdminAppointments()).called(1);
        },
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'preserves appointments and emits action error when cancellation fails',
        build: () {
          when(
            () => repository.cancelAppointment('appointment-1'),
          ).thenThrow(Exception('Failed to cancel appointment'));

          return AdminAppointmentsCubit(repository);
        },
        seed: () => AdminAppointmentsLoaded(appointments),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having((state) => state.actionError, 'action error', isNotNull)
              .having((state) => state.actionSuccess, 'action success', isNull),
        ],
        verify: (_) {
          verify(() => repository.cancelAppointment('appointment-1')).called(1);

          verifyNever(() => repository.getAdminAppointments());
        },
      );
    });

    group('completeAppointment', () {
      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'completes appointment and emits success message',
        build: () {
          when(
            () => repository.completeAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointments(),
          ).thenAnswer((_) async => appointments);

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having(
                (state) => state.actionSuccess,
                'action success',
                isNotNull,
              )
              .having((state) => state.actionError, 'action error', isNull),
        ],
        verify: (_) {
          verify(
            () => repository.completeAppointment('appointment-1'),
          ).called(1);

          verify(() => repository.getAdminAppointments()).called(1);
        },
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'preserves appointments and emits action error when completion fails',
        build: () {
          when(
            () => repository.completeAppointment('appointment-1'),
          ).thenThrow(Exception('Failed to complete appointment'));

          return AdminAppointmentsCubit(repository);
        },
        seed: () => AdminAppointmentsLoaded(appointments),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having((state) => state.actionError, 'action error', isNotNull)
              .having((state) => state.actionSuccess, 'action success', isNull),
        ],
        verify: (_) {
          verify(
            () => repository.completeAppointment('appointment-1'),
          ).called(1);

          verifyNever(() => repository.getAdminAppointments());
        },
      );
    });

    group('clearActionMessage', () {
      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'clears success message while preserving appointments',
        build: () => AdminAppointmentsCubit(repository),
        seed: () => AdminAppointmentsLoaded(
          appointments,
          actionSuccess: 'Appointment completed successfully',
        ),
        act: (cubit) => cubit.clearActionMessage(),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having((state) => state.actionSuccess, 'action success', isNull)
              .having((state) => state.actionError, 'action error', isNull),
        ],
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'clears error message while preserving appointments',
        build: () => AdminAppointmentsCubit(repository),
        seed: () => AdminAppointmentsLoaded(
          appointments,
          actionError: 'Unable to cancel appointment',
        ),
        act: (cubit) => cubit.clearActionMessage(),
        expect: () => [
          isA<AdminAppointmentsLoaded>()
              .having(
                (state) => state.appointments,
                'appointments',
                appointments,
              )
              .having((state) => state.actionError, 'action error', isNull),
        ],
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'does not emit when there is no action message',
        build: () => AdminAppointmentsCubit(repository),
        seed: () => AdminAppointmentsLoaded(appointments),
        act: (cubit) => cubit.clearActionMessage(),
        expect: () => [],
      );
    });
  });
}
