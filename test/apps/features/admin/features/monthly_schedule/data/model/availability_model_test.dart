import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AvailabilityModel', () {
    final json = <String, dynamic>{
      'id': 'availability-1',
      'schedule_id': 'schedule-1',
      'doctor_id': 'doctor-1',
      'medical_service_id': 'service-1',
      'work_date': '2026-11-15',
      'shift': 'morning',
      'start_time': '09:00:00',
      'end_time': '13:00:00',
      'slot_duration_minutes': 30,
    };

    test('should create AvailabilityModel from valid JSON', () {
      final result = AvailabilityModel.fromJson(json);

      expect(result.id, 'availability-1');
      expect(result.scheduleId, 'schedule-1');
      expect(result.doctorId, 'doctor-1');
      expect(result.medicalServiceId, 'service-1');
      expect(result.workDate, DateTime(2026, 11, 15));
      expect(result.shift, 'morning');
      expect(result.startTime, '09:00:00');
      expect(result.endTime, '13:00:00');
      expect(result.slotDurationMinutes, 30);
    });

    test('should parse work_date correctly', () {
      final result = AvailabilityModel.fromJson(json);

      expect(result.workDate.year, 2026);
      expect(result.workDate.month, 11);
      expect(result.workDate.day, 15);
    });

    test('should throw FormatException when work_date is invalid', () {
      final invalidJson = {...json, 'work_date': 'invalid-date'};

      expect(
        () => AvailabilityModel.fromJson(invalidJson),
        throwsFormatException,
      );
    });

    test('should throw when required field is missing', () {
      final invalidJson = Map<String, dynamic>.from(json)..remove('doctor_id');

      expect(
        () => AvailabilityModel.fromJson(invalidJson),
        throwsA(isA<TypeError>()),
      );
    });

    test('should throw when slot_duration_minutes has wrong type', () {
      final invalidJson = {...json, 'slot_duration_minutes': '30'};

      expect(
        () => AvailabilityModel.fromJson(invalidJson),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
