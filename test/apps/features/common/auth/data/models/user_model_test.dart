
import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel', () {
    group('fromJson', () {
      test('creates a UserModel with all fields', () {
        final json = {
          'id': 'user-123',
          'full_name': 'Ahmed Mohamed',
          'email': 'ahmed@example.com',
          'phone': '+96812345678',
          'avatar_url': 'https://example.com/avatar.png',
          'role': 'patient',
          'is_active': true,
        };

        final user = UserModel.fromJson(json);

        expect(user.id, 'user-123');
        expect(user.fullName, 'Ahmed Mohamed');
        expect(user.email, 'ahmed@example.com');
        expect(user.phone, '+96812345678');
        expect(user.avatarUrl, 'https://example.com/avatar.png');
        expect(user.role, 'patient');
        expect(user.isActive, isTrue);
      });

      test('creates a UserModel when optional fields are null', () {
        final json = {
          'id': 'user-456',
          'full_name': 'Sara Ahmed',
          'email': null,
          'phone': null,
          'avatar_url': null,
          'role': 'admin',
          'is_active': true,
        };

        final user = UserModel.fromJson(json);

        expect(user.id, 'user-456');
        expect(user.fullName, 'Sara Ahmed');
        expect(user.email, isNull);
        expect(user.phone, isNull);
        expect(user.avatarUrl, isNull);
        expect(user.role, 'admin');
        expect(user.isActive, isTrue);
      });

      test('creates a UserModel with inactive account', () {
        final json = {
          'id': 'user-789',
          'full_name': 'Mohamed Ali',
          'email': 'mohamed@example.com',
          'phone': '+96898765432',
          'avatar_url': null,
          'role': 'patient',
          'is_active': false,
        };

        final user = UserModel.fromJson(json);

        expect(user.isActive, isFalse);
      });

      test('creates a UserModel when optional keys are missing', () {
        final json = {
          'id': 'user-101',
          'full_name': 'Fatima Ahmed',
          'role': 'patient',
          'is_active': true,
        };

        final user = UserModel.fromJson(json);

        expect(user.id, 'user-101');
        expect(user.fullName, 'Fatima Ahmed');
        expect(user.email, isNull);
        expect(user.phone, isNull);
        expect(user.avatarUrl, isNull);
      });
    });

    group('constructor', () {
      test('creates a UserModel with the provided values', () {
        const user = UserModel(
          id: 'user-123',
          fullName: 'Ahmed Mohamed',
          email: 'ahmed@example.com',
          phone: '+96812345678',
          avatarUrl: 'https://example.com/avatar.png',
          role: 'patient',
          isActive: true,
        );

        expect(user.id, 'user-123');
        expect(user.fullName, 'Ahmed Mohamed');
        expect(user.email, 'ahmed@example.com');
        expect(user.phone, '+96812345678');
        expect(user.avatarUrl, 'https://example.com/avatar.png');
        expect(user.role, 'patient');
        expect(user.isActive, isTrue);
      });

      test('allows optional fields to be omitted', () {
        const user = UserModel(
          id: 'user-456',
          fullName: 'Sara Ahmed',
          role: 'admin',
          isActive: true,
        );

        expect(user.email, isNull);
        expect(user.phone, isNull);
        expect(user.avatarUrl, isNull);
      });
    });
  });
}
