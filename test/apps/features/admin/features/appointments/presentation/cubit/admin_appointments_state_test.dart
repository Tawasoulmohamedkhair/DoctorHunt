import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdminAppointmentsState', () {
    final firstAppointment = const AdminAppointmentDetailsModel(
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
    );

    final secondAppointment = const AdminAppointmentDetailsModel(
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
    );

    group('AdminAppointmentsInitial', () {
      test('supports value equality', () {
        expect(
          const AdminAppointmentsInitial(),
          equals(const AdminAppointmentsInitial()),
        );
      });
    });

    group('AdminAppointmentsLoading', () {
      test('supports value equality', () {
        expect(
          const AdminAppointmentsLoading(),
          equals(const AdminAppointmentsLoading()),
        );
      });
    });

    group('AdminAppointmentsLoaded', () {
      test('stores appointments correctly', () {
        final appointments = [firstAppointment];
        final state = AdminAppointmentsLoaded(appointments);

        expect(state.appointments, appointments);
        expect(state.actionError, isNull);
        expect(state.actionSuccess, isNull);
      });

      test('supports value equality', () {
        final firstState = AdminAppointmentsLoaded([firstAppointment]);
        final secondState = AdminAppointmentsLoaded([firstAppointment]);

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        final firstState = AdminAppointmentsLoaded([firstAppointment]);
        final secondState = AdminAppointmentsLoaded([secondAppointment]);

        expect(firstState, isNot(equals(secondState)));
      });

      test('stores action error correctly', () {
        const errorMessage = 'Unable to cancel appointment';

        final state = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: errorMessage);

        expect(state.actionError, errorMessage);
      });

      test('stores action success correctly', () {
        const successMessage = 'Appointment cancelled successfully';

        final state = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionSuccess: successMessage);

        expect(state.actionSuccess, successMessage);
      });

      test('supports value equality when action errors are equal', () {
        final firstState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Cancellation failed');

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Cancellation failed');

        expect(firstState, equals(secondState));
      });

      test(
        'supports value equality when action success messages are equal',
        () {
          final firstState = AdminAppointmentsLoaded([
            firstAppointment,
          ], actionSuccess: 'Appointment completed successfully');

          final secondState = AdminAppointmentsLoaded([
            firstAppointment,
          ], actionSuccess: 'Appointment completed successfully');

          expect(firstState, equals(secondState));
        },
      );

      test('is not equal when action errors are different', () {
        final firstState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Cancellation failed');

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Completion failed');

        expect(firstState, isNot(equals(secondState)));
      });

      test('is not equal when action success messages are different', () {
        final firstState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionSuccess: 'Appointment completed successfully');

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionSuccess: 'Appointment cancelled successfully');

        expect(firstState, isNot(equals(secondState)));
      });

      test('is not equal when one state has an action error', () {
        final firstState = AdminAppointmentsLoaded([firstAppointment]);

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Cancellation failed');

        expect(firstState, isNot(equals(secondState)));
      });

      test('is not equal when one state has an action success', () {
        final firstState = AdminAppointmentsLoaded([firstAppointment]);

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionSuccess: 'Appointment completed successfully');

        expect(firstState, isNot(equals(secondState)));
      });

      test('is not equal when action error and success are different', () {
        final firstState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionError: 'Cancellation failed');

        final secondState = AdminAppointmentsLoaded([
          firstAppointment,
        ], actionSuccess: 'Appointment completed successfully');

        expect(firstState, isNot(equals(secondState)));
      });
    });

    group('AdminAppointmentsError', () {
      test('stores error message correctly', () {
        const state = AdminAppointmentsError('Unable to load appointments');

        expect(state.message, 'Unable to load appointments');
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentsError('Something went wrong');
        const secondState = AdminAppointmentsError('Something went wrong');

        expect(firstState, equals(secondState));
      });

      test('is not equal when messages are different', () {
        const firstState = AdminAppointmentsError('Loading failed');
        const secondState = AdminAppointmentsError('Cancellation failed');

        expect(firstState, isNot(equals(secondState)));
      });
    });
  });
}
