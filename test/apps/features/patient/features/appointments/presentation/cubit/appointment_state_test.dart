
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppointmentInitial', () {
    test('supports value equality', () {
      expect(
        const AppointmentInitial(),
        equals(const AppointmentInitial()),
      );
    });
  });

  group('AppointmentLoading', () {
    test('supports value equality', () {
      expect(
        const AppointmentLoading(),
        equals(const AppointmentLoading()),
      );
    });
  });

  group('AppointmentLoaded', () {
    test('stores the provided appointments', () {
      const appointments = <AppointmentModel>[];

      const state = AppointmentLoaded(appointments);

      expect(state.appointments, same(appointments));
    });

    test('supports value equality when appointments are equal', () {
      const first = AppointmentLoaded([]);
      const second = AppointmentLoaded([]);

      expect(first, equals(second));
    });

    test('is not equal when appointments differ', () {
      const first = AppointmentLoaded([]);
      const second = AppointmentLoaded([
        AppointmentModel(
          id: '1',
          status: 'confirmed',
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          hasReview: false,
        ),
      ]);

      expect(first, isNot(equals(second)));
    });
  });

  group('AppointmentError', () {
    test('stores the provided message', () {
      const state = AppointmentError('Unable to load appointments');

      expect(state.message, 'Unable to load appointments');
    });

    test('supports value equality when messages are equal', () {
      expect(
        const AppointmentError('Error'),
        equals(const AppointmentError('Error')),
      );
    });

    test('is not equal when messages differ', () {
      expect(
        const AppointmentError('First error'),
        isNot(equals(const AppointmentError('Second error'))),
      );
    });
  });
}
