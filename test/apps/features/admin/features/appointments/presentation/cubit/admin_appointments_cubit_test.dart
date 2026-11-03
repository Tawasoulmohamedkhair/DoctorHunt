import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository repository;

  final appointments = <Map<String, dynamic>>[
    {'id': 'appointment-1', 'status': 'upcoming'},
    {'id': 'appointment-2', 'status': 'completed'},
  ];

  setUp(() {
    repository = MockAppointmentRepository();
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
          isA<AdminAppointmentsLoaded>().having(
            (state) => state.appointments,
            'appointments',
            appointments,
          ),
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
        'cancels appointment and reloads appointments successfully',
        build: () {
          when(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointments(),
          ).thenAnswer((_) async => appointments);

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoading>(),
          isA<AdminAppointmentsLoaded>().having(
            (state) => state.appointments,
            'appointments',
            appointments,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).called(1);

          verify(() => repository.getAdminAppointments()).called(1);
        },
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'emits error when cancelling appointment fails',
        build: () {
          when(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).thenThrow(Exception('Failed to cancel appointment'));

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).called(1);

          verifyNever(() => repository.getAdminAppointments());
        },
      );
    });

    group('completeAppointment', () {
      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'completes appointment and reloads appointments successfully',
        build: () {
          when(
            () => repository.completeAdminAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointments(),
          ).thenAnswer((_) async => appointments);

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsLoading>(),
          isA<AdminAppointmentsLoaded>().having(
            (state) => state.appointments,
            'appointments',
            appointments,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.completeAdminAppointment('appointment-1'),
          ).called(1);

          verify(() => repository.getAdminAppointments()).called(1);
        },
      );

      blocTest<AdminAppointmentsCubit, AdminAppointmentsState>(
        'emits error when completing appointment fails',
        build: () {
          when(
            () => repository.completeAdminAppointment('appointment-1'),
          ).thenThrow(Exception('Failed to complete appointment'));

          return AdminAppointmentsCubit(repository);
        },
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.completeAdminAppointment('appointment-1'),
          ).called(1);

          verifyNever(() => repository.getAdminAppointments());
        },
      );
    });
  });
}
