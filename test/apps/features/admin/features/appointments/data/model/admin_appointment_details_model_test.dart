import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdminAppointmentDetailsModel', () {
    final json = {
      'id': 'appointment-1',
      'status': 'upcoming',
      'appointment_time': '10:30:00',
      'fee_at_booking': 25,
      'patients': {
        'users': {
          'full_name': 'Mohamed Ali',
          'email': 'patient@example.com',
          'phone': '123456789',
          'avatar_url': 'https://example.com/avatar.png',
        },
      },
      'doctor_availability': {
        'work_date': '2026-11-01',
        'shift': 'morning',
        'start_time': '09:00:00',
        'end_time': '12:00:00',
        'doctors': {
          'full_name': 'Dr. Ahmed',
          'image_url': 'https://example.com/doctor.png',
          'specialties': {'name': 'Cardiology'},
        },
        'medical_services': {'name': 'Consultation'},
      },
    };

    test('fromJson creates model with correct values', () {
      final model = AdminAppointmentDetailsModel.fromJson(json);

      expect(model.id, 'appointment-1');
      expect(model.status, 'upcoming');
      expect(model.appointmentTime, '10:30:00');
      expect(model.feeAtBooking, 25);
      expect(model.serviceName, 'Consultation');
    });

    test('fromJson creates patient details correctly', () {
      final model = AdminAppointmentDetailsModel.fromJson(json);

      expect(model.patient.fullName, 'Mohamed Ali');
      expect(model.patient.email, 'patient@example.com');
      expect(model.patient.phone, '123456789');
      expect(model.patient.avatarUrl, 'https://example.com/avatar.png');
    });

    test('fromJson creates doctor details correctly', () {
      final model = AdminAppointmentDetailsModel.fromJson(json);

      expect(model.doctor.fullName, 'Dr. Ahmed');
      expect(model.doctor.imageUrl, 'https://example.com/doctor.png');
      expect(model.doctor.specialtyName, 'Cardiology');
    });

    test('fromJson creates availability details correctly', () {
      final model = AdminAppointmentDetailsModel.fromJson(json);

      expect(model.availability.workDate, '2026-11-01');
      expect(model.availability.shift, 'morning');
      expect(model.availability.startTime, '09:00:00');
      expect(model.availability.endTime, '12:00:00');
    });

    test('supports missing nested data with default values', () {
      final model = AdminAppointmentDetailsModel.fromJson({
        'id': 'appointment-2',
        'status': 'upcoming',
      });

      expect(model.id, 'appointment-2');
      expect(model.status, 'upcoming');
      expect(model.appointmentTime, isNull);
      expect(model.feeAtBooking, isNull);
      expect(model.serviceName, isNull);

      expect(model.patient.fullName, '');
      expect(model.patient.email, '');
      expect(model.patient.phone, '');
      expect(model.patient.avatarUrl, isNull);

      expect(model.doctor.fullName, '');
      expect(model.doctor.imageUrl, isNull);
      expect(model.doctor.specialtyName, '');

      expect(model.availability.workDate, isNull);
      expect(model.availability.shift, isNull);
      expect(model.availability.startTime, isNull);
      expect(model.availability.endTime, isNull);
    });

    test('converts list relationships into their first map', () {
      final listJson = {
        ...json,
        'patients': {
          'users': [
            {
              'full_name': 'Mohamed Ali',
              'email': 'patient@example.com',
              'phone': '123456789',
            },
          ],
        },
        'doctor_availability': {
          'work_date': '2026-11-01',
          'doctors': [
            {
              'full_name': 'Dr. Ahmed',
              'specialties': [
                {'name': 'Cardiology'},
              ],
            },
          ],
          'medical_services': [
            {'name': 'Consultation'},
          ],
        },
      };

      final model = AdminAppointmentDetailsModel.fromJson(listJson);

      expect(model.patient.fullName, 'Mohamed Ali');
      expect(model.doctor.fullName, 'Dr. Ahmed');
      expect(model.doctor.specialtyName, 'Cardiology');
      expect(model.serviceName, 'Consultation');
    });

    test('supports numeric fee values', () {
      final model = AdminAppointmentDetailsModel.fromJson({
        ...json,
        'fee_at_booking': 30.5,
      });

      expect(model.feeAtBooking, 30.5);
    });

    test('supports null optional values', () {
      final model = AdminAppointmentDetailsModel.fromJson({
        ...json,
        'appointment_time': null,
        'fee_at_booking': null,
        'patients': {
          'users': {
            'full_name': null,
            'email': null,
            'phone': null,
            'avatar_url': null,
          },
        },
        'doctor_availability': {
          'doctors': {
            'full_name': null,
            'image_url': null,
            'specialties': {'name': null},
          },
        },
      });

      expect(model.appointmentTime, isNull);
      expect(model.feeAtBooking, isNull);
      expect(model.patient.fullName, '');
      expect(model.patient.email, '');
      expect(model.patient.phone, '');
      expect(model.patient.avatarUrl, isNull);
      expect(model.doctor.fullName, '');
      expect(model.doctor.imageUrl, isNull);
      expect(model.doctor.specialtyName, '');
      expect(model.serviceName, isNull);
    });

    test('supports value equality', () {
      final first = AdminAppointmentDetailsModel.fromJson(json);
      final second = AdminAppointmentDetailsModel.fromJson(json);

      expect(first, equals(second));
    });

    test('is not equal when appointment data is different', () {
      final first = AdminAppointmentDetailsModel.fromJson(json);

      final second = AdminAppointmentDetailsModel.fromJson({
        ...json,
        'id': 'appointment-2',
      });

      expect(first, isNot(equals(second)));
    });

    test('includes nested models in equality comparison', () {
      final first = AdminAppointmentDetailsModel.fromJson(json);

      final second = AdminAppointmentDetailsModel.fromJson({
        ...json,
        'patients': {
          'users': {
            'full_name': 'Another Patient',
            'email': 'patient@example.com',
            'phone': '123456789',
            'avatar_url': 'https://example.com/avatar.png',
          },
        },
      });

      expect(first, isNot(equals(second)));
    });
  });

  group('PatientDetailsModel', () {
    const first = PatientDetailsModel(
      fullName: 'Mohamed Ali',
      email: 'patient@example.com',
      phone: '123456789',
      avatarUrl: 'https://example.com/avatar.png',
    );

    const second = PatientDetailsModel(
      fullName: 'Mohamed Ali',
      email: 'patient@example.com',
      phone: '123456789',
      avatarUrl: 'https://example.com/avatar.png',
    );

    test('supports value equality', () {
      expect(first, equals(second));
    });

    test('is not equal when properties are different', () {
      const different = PatientDetailsModel(
        fullName: 'Another Patient',
        email: 'patient@example.com',
        phone: '123456789',
      );

      expect(first, isNot(equals(different)));
    });
  });

  group('DoctorDetailsModel', () {
    const first = DoctorDetailsModel(
      fullName: 'Dr. Ahmed',
      imageUrl: 'https://example.com/doctor.png',
      specialtyName: 'Cardiology',
    );

    const second = DoctorDetailsModel(
      fullName: 'Dr. Ahmed',
      imageUrl: 'https://example.com/doctor.png',
      specialtyName: 'Cardiology',
    );

    test('supports value equality', () {
      expect(first, equals(second));
    });

    test('is not equal when properties are different', () {
      const different = DoctorDetailsModel(
        fullName: 'Dr. Ali',
        specialtyName: 'Cardiology',
      );

      expect(first, isNot(equals(different)));
    });
  });

  group('AppointmentAvailabilityModel', () {
    const first = AppointmentAvailabilityModel(
      workDate: '2026-11-01',
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    );

    const second = AppointmentAvailabilityModel(
      workDate: '2026-11-01',
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    );

    test('supports value equality', () {
      expect(first, equals(second));
    });

    test('is not equal when properties are different', () {
      const different = AppointmentAvailabilityModel(
        workDate: '2026-11-02',
        shift: 'morning',
        startTime: '09:00:00',
        endTime: '12:00:00',
      );

      expect(first, isNot(equals(different)));
    });

    test('supports null optional values', () {
      const model = AppointmentAvailabilityModel();

      expect(model.workDate, isNull);
      expect(model.shift, isNull);
      expect(model.startTime, isNull);
      expect(model.endTime, isNull);
    });
  });
}
