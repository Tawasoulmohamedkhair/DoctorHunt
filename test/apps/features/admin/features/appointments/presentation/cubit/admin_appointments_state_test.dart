import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdminAppointmentsState', () {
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
      final appointments = <Map<String, dynamic>>[
        {'id': 'appointment-1', 'status': 'upcoming'},
      ];

      test('stores appointments correctly', () {
        final state = AdminAppointmentsLoaded(appointments);

        expect(state.appointments, appointments);
      });

      test('supports value equality', () {
        final firstState = AdminAppointmentsLoaded(appointments);
        final secondState = AdminAppointmentsLoaded(appointments);

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        final firstState = AdminAppointmentsLoaded([
          {'id': 'appointment-1'},
        ]);

        final secondState = AdminAppointmentsLoaded([
          {'id': 'appointment-2'},
        ]);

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
