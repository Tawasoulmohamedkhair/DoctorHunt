
import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AdminModel admin;

  setUp(() {
    admin = const AdminModel(
      fullName: 'Dr. Ahmed',
      email: 'admin@example.com',
      clinicLocation: 'Muscat',
      avatarUrl: 'https://example.com/avatar.png',
    );
  });

  group('AdminSettingsState', () {
    test('has correct default values', () {
      const state = AdminSettingsState();

      expect(state.status, AdminSettingsStatus.initial);
      expect(state.admin, isNull);
      expect(state.errorMessage, isNull);
    });

    test('creates state with provided values', () {
      final state = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
        errorMessage: 'Test error',
      );

      expect(state.status, AdminSettingsStatus.success);
      expect(state.admin, admin);
      expect(state.errorMessage, 'Test error');
    });

    test('updates status using copyWith', () {
      final state = AdminSettingsState(
        admin: admin,
        errorMessage: 'Previous error',
      );

      final updatedState = state.copyWith(
        status: AdminSettingsStatus.loading,
      );

      expect(updatedState.status, AdminSettingsStatus.loading);
      expect(updatedState.admin, admin);
      expect(updatedState.errorMessage, 'Previous error');
    });

    test('updates admin using copyWith', () {
      const state = AdminSettingsState();

      final updatedState = state.copyWith(admin: admin);

      expect(updatedState.admin, admin);
      expect(updatedState.status, AdminSettingsStatus.initial);
      expect(updatedState.errorMessage, isNull);
    });

    test('updates errorMessage using copyWith', () {
      const state = AdminSettingsState();

      final updatedState = state.copyWith(
        errorMessage: 'Failed to load admin settings',
      );

      expect(
        updatedState.errorMessage,
        'Failed to load admin settings',
      );
    });

    test('preserves existing values when copyWith parameters are omitted', () {
      final state = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
        errorMessage: 'Existing error',
      );

      final updatedState = state.copyWith();

      expect(updatedState.status, state.status);
      expect(updatedState.admin, state.admin);
      expect(updatedState.errorMessage, state.errorMessage);
    });

    test('clears errorMessage when clearErrorMessage is true', () {
      final state = AdminSettingsState(
        status: AdminSettingsStatus.failure,
        admin: admin,
        errorMessage: 'Something went wrong',
      );

      final updatedState = state.copyWith(
        clearErrorMessage: true,
      );

      expect(updatedState.errorMessage, isNull);
      expect(updatedState.status, state.status);
      expect(updatedState.admin, admin);
    });

    test('clearErrorMessage takes precedence over errorMessage', () {
      const state = AdminSettingsState();

      final updatedState = state.copyWith(
        errorMessage: 'New error',
        clearErrorMessage: true,
      );

      expect(updatedState.errorMessage, isNull);
    });

    test('supports equality when all properties are equal', () {
      final firstState = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
        errorMessage: null,
      );

      final secondState = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
        errorMessage: null,
      );

      expect(firstState, equals(secondState));
    });

    test('returns different states when properties differ', () {
      final firstState = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
      );

      final secondState = AdminSettingsState(
        status: AdminSettingsStatus.failure,
        admin: admin,
      );

      expect(firstState, isNot(equals(secondState)));
    });

    test('includes all properties in Equatable props', () {
      final state = AdminSettingsState(
        status: AdminSettingsStatus.success,
        admin: admin,
        errorMessage: 'Test error',
      );

      expect(
        state.props,
        [AdminSettingsStatus.success, admin, 'Test error'],
      );
    });
  });
}
