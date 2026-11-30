import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository repository;

  const appointment = AppointmentModel(
    id: 'appointment-1',
    status: 'confirmed',
    doctorName: 'Mohamed Ahmed',
    specialtyName: 'Cardiology',
    doctorId: 'doctor-1',
    hasReview: false,
  );

  const appointments = <AppointmentModel>[appointment];

  setUp(() {
    repository = MockAppointmentRepository();
  });

  group('AppointmentCubit', () {
    test('initial state is AppointmentInitial', () {
      final cubit = AppointmentCubit(repository);

      expect(cubit.state, const AppointmentInitial());

      cubit.close();
    });

    group('getMyAppointments', () {
      blocTest<AppointmentCubit, AppointmentState>(
        'emits Loading then Loaded when fetching succeeds',
        setUp: () {
          when(
            () => repository.getMyAppointments(),
          ).thenAnswer((_) async => appointments);
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) => cubit.getMyAppointments(),
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(appointments),
        ],
        verify: (_) {
          verify(() => repository.getMyAppointments()).called(1);
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'emits Loading then Error when fetching fails',
        setUp: () {
          when(
            () => repository.getMyAppointments(),
          ).thenThrow(Exception('Failed to load appointments'));
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) => cubit.getMyAppointments(),
        expect: () => [const AppointmentLoading(), isA<AppointmentError>()],
        verify: (_) {
          verify(() => repository.getMyAppointments()).called(1);
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'emits Loaded with an empty list when no appointments exist',
        setUp: () {
          when(
            () => repository.getMyAppointments(),
          ).thenAnswer((_) async => <AppointmentModel>[]);
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) => cubit.getMyAppointments(),
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(<AppointmentModel>[]),
        ],
      );
    });

    group('cancelAppointment', () {
      blocTest<AppointmentCubit, AppointmentState>(
        'cancels appointment then reloads appointments',
        setUp: () {
          when(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).thenAnswer((_) async {});

          when(
            () => repository.getMyAppointments(),
          ).thenAnswer((_) async => appointments);
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.cancelAppointment('appointment-1');
        },
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(appointments),
        ],
        verify: (_) {
          verify(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).called(1);

          verify(() => repository.getMyAppointments()).called(1);
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'does not emit a new state when cancellation fails',
        setUp: () {
          when(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).thenThrow(Exception('Cancellation failed'));
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.cancelAppointment('appointment-1');
        },
        expect: () => <AppointmentState>[],
        verify: (_) {
          verify(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).called(1);

          verifyNever(() => repository.getMyAppointments());
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'keeps previous appointments when reloading after cancellation fails',
        setUp: () {
          var callCount = 0;

          when(() => repository.getMyAppointments()).thenAnswer((_) async {
            callCount++;

            if (callCount == 1) {
              return appointments;
            }

            throw Exception('Reload failed');
          });

          when(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).thenAnswer((_) async {});
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.getMyAppointments();
          await cubit.cancelAppointment('appointment-1');
        },
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(appointments),
          const AppointmentLoading(),
          isA<AppointmentLoaded>().having(
            (state) => state.refreshErrorCode,
            'refreshErrorCode',
            isNotNull,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.cancelPatientAppointment('appointment-1'),
          ).called(1);

          verify(() => repository.getMyAppointments()).called(2);
        },
      );
    });

    group('submitReview', () {
      blocTest<AppointmentCubit, AppointmentState>(
        'submits review without reloading appointments',
        setUp: () {
          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 5,
              comment: 'Excellent doctor',
            ),
          ).thenAnswer((_) async {});
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) => cubit.submitReview(
          appointmentId: 'appointment-1',
          doctorId: 'doctor-1',
          rating: 5,
          comment: 'Excellent doctor',
        ),
        expect: () => <AppointmentState>[],
        verify: (_) {
          verify(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 5,
              comment: 'Excellent doctor',
            ),
          ).called(1);

          verifyNever(() => repository.getMyAppointments());
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'emits Error when submitting review fails',
        setUp: () {
          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 5,
              comment: null,
            ),
          ).thenThrow(Exception('Review submission failed'));
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) => cubit.submitReview(
          appointmentId: 'appointment-1',
          doctorId: 'doctor-1',
          rating: 5,
        ),
        expect: () => [isA<AppointmentError>()],
      );
    });

    group('rateAppointment', () {
      blocTest<AppointmentCubit, AppointmentState>(
        'submits review then reloads appointments',
        setUp: () {
          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: 'Good experience',
            ),
          ).thenAnswer((_) async {});

          when(
            () => repository.getMyAppointments(),
          ).thenAnswer((_) async => appointments);
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.rateAppointment(
            appointmentId: 'appointment-1',
            doctorId: 'doctor-1',
            rating: 4,
            comment: 'Good experience',
          );
        },
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(appointments),
        ],
        verify: (_) {
          verify(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: 'Good experience',
            ),
          ).called(1);

          verify(() => repository.getMyAppointments()).called(1);
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'does not emit a new state when submitting rating fails',
        setUp: () {
          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: null,
            ),
          ).thenThrow(Exception('Rating failed'));
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.rateAppointment(
            appointmentId: 'appointment-1',
            doctorId: 'doctor-1',
            rating: 4,
          );
        },
        expect: () => <AppointmentState>[],
        verify: (_) {
          verifyNever(() => repository.getMyAppointments());
        },
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'emits Error when reloading appointments fails without cached data',
        setUp: () {
          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: null,
            ),
          ).thenAnswer((_) async {});

          when(
            () => repository.getMyAppointments(),
          ).thenThrow(Exception('Reload failed'));
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.rateAppointment(
            appointmentId: 'appointment-1',
            doctorId: 'doctor-1',
            rating: 4,
          );
        },
        expect: () => [const AppointmentLoading(), isA<AppointmentError>()],
      );

      blocTest<AppointmentCubit, AppointmentState>(
        'keeps previous appointments when reloading after rating fails',
        setUp: () {
          var callCount = 0;

          when(() => repository.getMyAppointments()).thenAnswer((_) async {
            callCount++;

            if (callCount == 1) {
              return appointments;
            }

            throw Exception('Reload failed');
          });

          when(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: null,
            ),
          ).thenAnswer((_) async {});
        },
        build: () => AppointmentCubit(repository),
        act: (cubit) async {
          await cubit.getMyAppointments();

          await cubit.rateAppointment(
            appointmentId: 'appointment-1',
            doctorId: 'doctor-1',
            rating: 4,
          );
        },
        expect: () => [
          const AppointmentLoading(),
          const AppointmentLoaded(appointments),
          const AppointmentLoading(),
          isA<AppointmentLoaded>().having(
            (state) => state.refreshErrorCode,
            'refreshErrorCode',
            isNotNull,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.submitReview(
              appointmentId: 'appointment-1',
              doctorId: 'doctor-1',
              rating: 4,
              comment: null,
            ),
          ).called(1);

          verify(() => repository.getMyAppointments()).called(2);
        },
      );
    });
  });
}
