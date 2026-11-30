import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminAppointmentRepository extends Mock
    implements AdminAppointmentRepository {}

void main() {
  late MockAdminAppointmentRepository repository;

  const appointment = AdminAppointmentDetailsModel(
    id: 'appointment-1',
    status: 'upcoming',
    appointmentTime: '2026-11-01T10:00:00',
    patient: PatientDetailsModel(
      fullName: 'Patient One',
      email: 'patient@example.com',
      phone: '123456789',
    ),
    doctor: DoctorDetailsModel(
      fullName: 'Doctor One',
      specialtyName: 'Cardiology',
    ),
    availability: AppointmentAvailabilityModel(
      workDate: '2026-11-01',
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    ),
  );

  setUp(() {
    repository = MockAdminAppointmentRepository();
  });

  group('AdminAppointmentDetailsCubit', () {
    group('loadAppointment', () {
      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits loading and loaded when appointment is found',
        build: () {
          when(
            () => repository.getAppointmentById('appointment-1'),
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
            () => repository.getAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when appointment is not found',
        build: () {
          when(
            () => repository.getAppointmentById('appointment-1'),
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
            () => repository.getAppointmentById('appointment-1'),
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
            () => repository.cancelAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAppointmentById('appointment-1'),
          ).thenAnswer((_) async => appointment);

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => const AdminAppointmentDetailsLoaded(appointment),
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
          verify(() => repository.cancelAppointment('appointment-1')).called(1);

          verify(
            () => repository.getAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when cancellation fails',
        build: () {
          when(
            () => repository.cancelAppointment('appointment-1'),
          ).thenThrow(Exception('Cancellation failed'));

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => const AdminAppointmentDetailsLoaded(appointment),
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
          verify(() => repository.cancelAppointment('appointment-1')).called(1);

          verifyNever(() => repository.getAppointmentById('appointment-1'));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not cancel appointment when status is not upcoming',
        build: () => AdminAppointmentDetailsCubit(repository),
        seed: () => const AdminAppointmentDetailsLoaded(
          AdminAppointmentDetailsModel(
            id: 'appointment-1',
            status: 'completed',
            patient: PatientDetailsModel(
              fullName: 'Patient One',
              email: 'patient@example.com',
              phone: '123456789',
            ),
            doctor: DoctorDetailsModel(
              fullName: 'Doctor One',
              specialtyName: 'Cardiology',
            ),
            availability: AppointmentAvailabilityModel(),
          ),
        ),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.cancelAppointment(any()));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not cancel appointment when state is not loaded',
        build: () => AdminAppointmentDetailsCubit(repository),
        act: (cubit) => cubit.cancelAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.cancelAppointment(any()));
        },
      );
    });

    group('completeAppointment', () {
      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'completes appointment and reloads its details successfully',
        build: () {
          when(
            () => repository.completeAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getAppointmentById('appointment-1'),
          ).thenAnswer((_) async => appointment);

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => const AdminAppointmentDetailsLoaded(appointment),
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
            () => repository.completeAppointment('appointment-1'),
          ).called(1);

          verify(
            () => repository.getAppointmentById('appointment-1'),
          ).called(1);
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'emits error when completing appointment fails',
        build: () {
          when(
            () => repository.completeAppointment('appointment-1'),
          ).thenThrow(Exception('Completion failed'));

          return AdminAppointmentDetailsCubit(repository);
        },
        seed: () => const AdminAppointmentDetailsLoaded(appointment),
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
            () => repository.completeAppointment('appointment-1'),
          ).called(1);

          verifyNever(() => repository.getAppointmentById('appointment-1'));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not complete appointment when status is not upcoming',
        build: () => AdminAppointmentDetailsCubit(repository),
        seed: () => const AdminAppointmentDetailsLoaded(
          AdminAppointmentDetailsModel(
            id: 'appointment-1',
            status: 'cancelled',
            patient: PatientDetailsModel(
              fullName: 'Patient One',
              email: 'patient@example.com',
              phone: '123456789',
            ),
            doctor: DoctorDetailsModel(
              fullName: 'Doctor One',
              specialtyName: 'Cardiology',
            ),
            availability: AppointmentAvailabilityModel(),
          ),
        ),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.completeAppointment(any()));
        },
      );

      blocTest<AdminAppointmentDetailsCubit, AdminAppointmentDetailsState>(
        'does not complete appointment when state is not loaded',
        build: () => AdminAppointmentDetailsCubit(repository),
        act: (cubit) => cubit.completeAppointment('appointment-1'),
        expect: () => [],
        verify: (_) {
          verifyNever(() => repository.completeAppointment(any()));
        },
      );
    });
  });
}
