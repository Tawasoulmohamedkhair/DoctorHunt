import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
      fullName: 'Dr. Ahmed',
      specialtyName: 'Cardiology',
    ),
    availability: AppointmentAvailabilityModel(
      workDate: '2026-11-01',
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    ),
  );

  const differentAppointment = AdminAppointmentDetailsModel(
    id: 'appointment-2',
    status: 'upcoming',
    patient: PatientDetailsModel(
      fullName: 'Patient Two',
      email: 'patient2@example.com',
      phone: '987654321',
    ),
    doctor: DoctorDetailsModel(
      fullName: 'Dr. Ahmed',
      specialtyName: 'Cardiology',
    ),
    availability: AppointmentAvailabilityModel(
      workDate: '2026-11-02',
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    ),
  );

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
      test('stores appointment correctly', () {
        const state = AdminAppointmentDetailsLoaded(appointment);

        expect(state.appointment, appointment);
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentDetailsLoaded(appointment);
        const secondState = AdminAppointmentDetailsLoaded(appointment);

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        const firstState = AdminAppointmentDetailsLoaded(appointment);
        const secondState = AdminAppointmentDetailsLoaded(differentAppointment);

        expect(firstState, isNot(equals(secondState)));
      });
    });

    group('AdminAppointmentDetailsActionLoading', () {
      test('stores appointment correctly', () {
        const state = AdminAppointmentDetailsActionLoading(appointment);

        expect(state.appointment, appointment);
      });

      test('supports value equality', () {
        const firstState = AdminAppointmentDetailsActionLoading(appointment);

        const secondState = AdminAppointmentDetailsActionLoading(appointment);

        expect(firstState, equals(secondState));
      });

      test('is not equal when appointments are different', () {
        const firstState = AdminAppointmentDetailsActionLoading(appointment);

        const secondState = AdminAppointmentDetailsActionLoading(
          differentAppointment,
        );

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
