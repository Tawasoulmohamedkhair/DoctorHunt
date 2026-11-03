import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository repository;

  final appointment = <String, dynamic>{
    'id': 'appointment-1',
    'status': 'upcoming',
    'appointment_time': '2026-11-01T10:00:00',
  };

  setUp(() {
    repository = MockAppointmentRepository();
  });

  group('AdminAppointmentDetailsCubit', () {
    group('loadAppointment', () {
      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits loading and loaded when appointment is found',
        build: () {
          when(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).thenAnswer((_) async => appointment);

          return AdminAppointmentDetailsCubit(repository);
        },
        act: (cubit) => cubit.loadAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsLoading>(),
          isA<AdminAppointmentDetailsLoaded>().having(
            (state) => state.appointment,
            'appointment',
            appointment,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when appointment is not found',
        build: () {
          when(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).thenAnswer((_) async => null);

          return AdminAppointmentDetailsCubit(repository);
        },
        act: (cubit) => cubit.loadAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsLoading>(),
          isA<AdminAppointmentDetailsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when loading appointment fails',
        build: () {
          when(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).thenThrow(Exception('Failed to load appointment'));

          return AdminAppointmentDetailsCubit(repository);
        },
        act: (cubit) => cubit.loadAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsLoading>(),
          isA<AdminAppointmentDetailsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
      );
    });

    group('cancelAppointment', () {
      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'cancels appointment and reloads its details successfully',
        build: () {
          when(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).thenAnswer((_) async => appointment);

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => AdminAppointmentDetailsLoaded(appointment),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsActionLoading>().having(
            (state) => state.appointment,
            'appointment',
            appointment,
          ),
          isA<AdminAppointmentDetailsLoading>(),
          isA<AdminAppointmentDetailsLoaded>().having(
            (state) => state.appointment,
            'appointment',
            appointment,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).called(1);

          verify(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when cancellation fails',
        build: () {
          when(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).thenThrow(Exception('Cancellation failed'));

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => AdminAppointmentDetailsLoaded(appointment),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsActionLoading>(),
          isA<AdminAppointmentDetailsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.cancelAdminAppointment('appointment-1'),
          ).called(1);

          verifyNever(
            () => repository.getAdminAppointmentById('appointment-1'),
          );
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not cancel appointment when status is not upcoming',
        build: () => AdminAppointmentDetailsCubit(repository),
        seed: () => AdminAppointmentDetailsLoaded({
          ...appointment,
          'status': 'completed',
        }),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.cancelAdminAppointment(any()));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not cancel appointment when state is not loaded',
        build: () => AdminAppointmentDetailsCubit(repository),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.cancelAdminAppointment(any()));
        },
      );
    });

    group('completeAppointment', () {
      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'completes appointment and reloads its details successfully',
        build: () {
          when(
            () => repository.completeAdminAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).thenAnswer((_) async => appointment);

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => AdminAppointmentDetailsLoaded(appointment),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsActionLoading>().having(
            (state) => state.appointment,
            'appointment',
            appointment,
          ),
          isA<AdminAppointmentDetailsLoading>(),
          isA<AdminAppointmentDetailsLoaded>().having(
            (state) => state.appointment,
            'appointment',
            appointment,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.completeAdminAppointment('appointment-1'),
          ).called(1);

          verify(
            () => repository.getAdminAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when completing appointment fails',
        build: () {
          when(
            () => repository.completeAdminAppointment('appointment-1'),
          ).thenThrow(Exception('Completion failed'));

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => AdminAppointmentDetailsLoaded(appointment),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [
          isA<AdminAppointmentDetailsActionLoading>(),
          isA<AdminAppointmentDetailsError>().having(
            (state) => state.message,
            'error message',
            isNotEmpty,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.completeAdminAppointment('appointment-1'),
          ).called(1);

          verifyNever(
            () => repository.getAdminAppointmentById('appointment-1'),
          );
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not complete appointment when status is not upcoming',
        build: () => AdminAppointmentDetailsCubit(repository),
        seed: () => AdminAppointmentDetailsLoaded({
          ...appointment,
          'status': 'cancelled',
        }),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.completeAdminAppointment(any()));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not complete appointment when state is not loaded',
        build: () => AdminAppointmentDetailsCubit(repository),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.completeAdminAppointment(any()));
        },
      );
    });
  });
}
