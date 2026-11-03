import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClinicOperatingHoursModel', () {
    final json = {
      'day_of_week': 1,
      'shift': 'morning',
      'start_time': '08:00:00',
      'end_time': '12:00:00',
      'is_open': true,
    };

    test('fromJson creates a model with correct values', () {
      final model = ClinicOperatingHoursModel.fromJson(json);

      expect(model.dayOfWeek, 1);
      expect(model.shift, 'morning');
      expect(model.startTime, '08:00:00');
      expect(model.endTime, '12:00:00');
      expect(model.isOpen, isTrue);
    });

    test('fromJson handles closed operating hours', () {
      final model = ClinicOperatingHoursModel.fromJson({
        ...json,
        'is_open': false,
      });

      expect(model.isOpen, isFalse);
    });

    test('models with the same properties are equal', () {
      final first = ClinicOperatingHoursModel.fromJson(json);
      final second = ClinicOperatingHoursModel.fromJson(json);

      expect(first, equals(second));
    });
  });
}
