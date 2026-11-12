import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppointmentInitial', () {
    test('supports value equality', () {
      expect(const AppointmentInitial(), equals(const AppointmentInitial()));
    });
  });

  group('AppointmentLoading', () {
    test('supports value equality', () {
      expect(const AppointmentLoading(), equals(const AppointmentLoading()));
    });
  });

  group('AppointmentLoaded', () {
    test('stores the provided appointments', () {
      const appointments = <AppointmentModel>[];

      const state = AppointmentLoaded(appointments);

      expect(state.appointments, same(appointments));
      expect(state.refreshErrorCode, isNull);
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

    test('stores the refresh error code', () {
      const state = AppointmentLoaded(
        [],
        refreshErrorCode: AppErrorCode.network,
      );

      expect(state.refreshErrorCode, AppErrorCode.network);
    });

    test('is not equal when refresh error codes differ', () {
      const first = AppointmentLoaded(
        [],
        refreshErrorCode: AppErrorCode.network,
      );

      const second = AppointmentLoaded(
        [],
        refreshErrorCode: AppErrorCode.database,
      );

      expect(first, isNot(equals(second)));
    });
  });

  group('AppointmentError', () {
    test('stores the provided error code', () {
      const state = AppointmentError(AppErrorCode.unexpected);

      expect(state.errorCode, AppErrorCode.unexpected);
    });

    test('supports value equality when error codes are equal', () {
      expect(
        const AppointmentError(AppErrorCode.network),
        equals(const AppointmentError(AppErrorCode.network)),
      );
    });

    test('is not equal when error codes differ', () {
      expect(
        const AppointmentError(AppErrorCode.network),
        isNot(equals(const AppointmentError(AppErrorCode.database))),
      );
    });
  });
}
