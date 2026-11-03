
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppointmentModel', () {
    group('fromJson', () {
      test('should parse all fields correctly when JSON is complete', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-1',
          'status': 'confirmed',
          'appointment_time': '10:30:00',
          'fee_at_booking': 15.5,
          'doctor_availability': {
            'work_date': '2026-10-30',
            'doctors': {
              'id': 'doctor-1',
              'full_name': 'Mohamed Ahmed',
              'image_url': 'https://example.com/doctor.png',
              'specialties': {
                'name': 'Cardiology',
              },
            },
            'medical_services': {
              'name': 'Consultation',
            },
          },
          'reviews': [
            {'id': 'review-1'},
          ],
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.id, 'appointment-1');
        expect(result.status, 'confirmed');
        expect(result.doctorName, 'Mohamed Ahmed');
        expect(result.specialtyName, 'Cardiology');
        expect(result.doctorId, 'doctor-1');
        expect(result.imageUrl, 'https://example.com/doctor.png');
        expect(result.appointmentDate, '2026-10-30');
        expect(result.appointmentTime, '10:30:00');
        expect(result.serviceName, 'Consultation');
        expect(result.fee, 15.5);
        expect(result.hasReview, isTrue);
      });

      test('should use default names when doctor data is missing', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 1,
          'doctor_availability': <String, dynamic>{},
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.id, '1');
        expect(result.doctorName, 'Doctor');
        expect(result.specialtyName, 'Specialist');
        expect(result.doctorId, isNull);
        expect(result.imageUrl, isNull);
        expect(result.appointmentDate, isNull);
        expect(result.appointmentTime, isNull);
        expect(result.serviceName, isNull);
        expect(result.fee, isNull);
        expect(result.hasReview, isFalse);
      });

      test('should parse doctor_availability when returned as a list', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-2',
          'doctor_availability': [
            {
              'work_date': '2026-10-31',
              'doctors': {
                'id': 'doctor-2',
                'full_name': 'Sara Ali',
                'specialties': {
                  'name': 'Dermatology',
                },
              },
              'medical_services': {
                'name': 'Follow-up',
              },
            },
          ],
          'reviews': <dynamic>[],
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.doctorName, 'Sara Ali');
        expect(result.doctorId, 'doctor-2');
        expect(result.specialtyName, 'Dermatology');
        expect(result.appointmentDate, '2026-10-31');
        expect(result.serviceName, 'Follow-up');
        expect(result.hasReview, isFalse);
      });

      test('should set hasReview to false when reviews are empty', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-3',
          'reviews': <dynamic>[],
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.hasReview, isFalse);
      });

      test('should set hasReview to false when reviews are null', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-4',
          'reviews': null,
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.hasReview, isFalse);
      });

      test('should set hasReview to true when reviews contain an item', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-5',
          'reviews': [
            {'id': 'review-1'},
          ],
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.hasReview, isTrue);
      });

      test('should use empty status when status is null', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-6',
          'status': null,
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.status, '');
      });

      test('should convert appointment id to string', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 123,
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.id, '123');
      });

      test('should accept an integer fee', () {
        // Arrange
        final json = <String, dynamic>{
          'id': 'appointment-7',
          'fee_at_booking': 20,
        };

        // Act
        final result = AppointmentModel.fromJson(json);

        // Assert
        expect(result.fee, 20);
      });
    });
  });
}
