import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DoctorServiceModel', () {
    final json = {
      'medical_service_id': 'service-1',
      'medical_services': {'name': 'Cardiology', 'is_active': true},
    };

    test('fromJson creates a model with correct values', () {
      final model = DoctorServiceModel.fromJson(json);

      expect(model.medicalServiceId, 'service-1');
      expect(model.name, 'Cardiology');
      expect(model.isActive, isTrue);
    });

    test('fromJson handles inactive service', () {
      final model = DoctorServiceModel.fromJson({
        'medical_service_id': 'service-2',
        'medical_services': {'name': 'Neurology', 'is_active': false},
      });

      expect(model.name, 'Neurology');
      expect(model.isActive, isFalse);
    });

    test('models with the same properties are equal', () {
      final first = DoctorServiceModel.fromJson(json);
      final second = DoctorServiceModel.fromJson(json);

      expect(first, equals(second));
    });
  });
}
