import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdminAppointmentDetailsState', () {
    group('AdminAppointmentDetailsInitial', () {
      test('supports value equality', () {
        expect(
          const AdminAppointmentDetailsInitial(),
          equals(const AdminAppointmentDetailsInitial()),
        );
      });
    });

    group('AdminAppointmentDetailsLoading', () {
      test('supports value equality', () {
        expect(
          const AdminAppointmentDetailsLoading(),
          equals(const AdminAppointmentDetailsLoading()),
        );
      });
    });

    group('AdminAppointmentDetailsLoaded', () {
      final appointment = <String, dynamic>{
        'id': 'appointment-1',
        'status': 'upcoming',
        'doctor_name': 'Dr. Ahmed',
      };

      test('stores appointment correctly', () {
        const state = AdminAppointmentDetailsLoaded({
          'id': 'appointment-1',
          'status': 'upcoming',
          'doctor_name': 'Dr. Ahmed',
        });

        expect(state.appointment, appointment);
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentDetailsLoaded({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        const secondState = AdminAppointmentDetailsLoaded({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        const firstState = AdminAppointmentDetailsLoaded({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        const secondState = AdminAppointmentDetailsLoaded({
          'id': 'appointment-2',
          'status': 'upcoming',
        });

        expect(firstState, isNot(equals(secondState)));
      });
    });

    group('AdminAppointmentDetailsActionLoading', () {
      test('stores appointment correctly', () {
        const appointment = {'id': 'appointment-1', 'status': 'upcoming'};

        const state = AdminAppointmentDetailsActionLoading(appointment);

        expect(state.appointment, appointment);
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentDetailsActionLoading({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        const secondState = AdminAppointmentDetailsActionLoading({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        const firstState = AdminAppointmentDetailsActionLoading({
          'id': 'appointment-1',
          'status': 'upcoming',
        });

        const secondState = AdminAppointmentDetailsActionLoading({
          'id': 'appointment-2',
          'status': 'upcoming',
        });

        expect(firstState, isNot(equals(secondState)));
      });
    });

    group('AdminAppointmentDetailsError', () {
      test('stores error message correctly', () {
        const state = AdminAppointmentDetailsError(
          'Unable to load appointment details',
        );

        expect(state.message, 'Unable to load appointment details');
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentDetailsError('Operation failed');
        const secondState = AdminAppointmentDetailsError('Operation failed');

        expect(firstState, equals(secondState));
      });

      test('is not equal when messages are different', () {
        const firstState = AdminAppointmentDetailsError('Loading failed');
        const secondState = AdminAppointmentDetailsError('Operation failed');

        expect(firstState, isNot(equals(secondState)));
      });
    });
  });
}
