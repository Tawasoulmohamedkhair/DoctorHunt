
import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/cubit/adminprofile_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminModel extends Mock implements AdminModel {}

void main() {
  late MockAdminModel admin;

  setUp(() {
    admin = MockAdminModel();
  });

  group('AdminProfileState', () {
    test('has correct default values', () {
      const state = AdminProfileState();

      expect(state.status, AdminProfileStatus.initial);
      expect(state.profile, isNull);
      expect(state.errorMessage, isNull);
    });

    test('creates state with provided values', () {
      final state = AdminProfileState(
        status: AdminProfileStatus.success,
        profile: admin,
        errorMessage: 'Test error',
      );

      expect(state.status, AdminProfileStatus.success);
      expect(state.profile, same(admin));
      expect(state.errorMessage, 'Test error');
    });

    group('copyWith', () {
      test('updates status', () {
        const state = AdminProfileState();

        final updatedState = state.copyWith(
          status: AdminProfileStatus.loading,
        );

        expect(updatedState.status, AdminProfileStatus.loading);
        expect(updatedState.profile, isNull);
        expect(updatedState.errorMessage, isNull);
      });

      test('updates profile', () {
        const state = AdminProfileState();

        final updatedState = state.copyWith(
          status: AdminProfileStatus.success,
          profile: admin,
        );

        expect(updatedState.status, AdminProfileStatus.success);
        expect(updatedState.profile, same(admin));
      });

      test('updates error message', () {
        const state = AdminProfileState();

        final updatedState = state.copyWith(
          status: AdminProfileStatus.failure,
          errorMessage: 'Unable to load profile',
        );

        expect(updatedState.status, AdminProfileStatus.failure);
        expect(updatedState.errorMessage, 'Unable to load profile');
      });

      test('preserves existing values when no new values are provided', () {
        final state = AdminProfileState(
          status: AdminProfileStatus.failure,
          profile: admin,
          errorMessage: 'Something went wrong',
        );

        final updatedState = state.copyWith();

        expect(updatedState.status, AdminProfileStatus.failure);
        expect(updatedState.profile, same(admin));
        expect(updatedState.errorMessage, 'Something went wrong');
      });

      test('clears error message when clearErrorMessage is true', () {
        const state = AdminProfileState(
          status: AdminProfileStatus.failure,
          errorMessage: 'Unable to load profile',
        );

        final updatedState = state.copyWith(
          status: AdminProfileStatus.loading,
          clearErrorMessage: true,
        );

        expect(updatedState.status, AdminProfileStatus.loading);
        expect(updatedState.errorMessage, isNull);
      });

      test('preserves error message when clearErrorMessage is false', () {
        const state = AdminProfileState(
          errorMessage: 'Unable to save profile',
        );

        final updatedState = state.copyWith(
          status: AdminProfileStatus.saving,
          clearErrorMessage: false,
        );

        expect(updatedState.errorMessage, 'Unable to save profile');
      });

      test('clearErrorMessage takes precedence over new error message', () {
        const state = AdminProfileState(
          errorMessage: 'Old error',
        );

        final updatedState = state.copyWith(
          errorMessage: 'New error',
          clearErrorMessage: true,
        );

        expect(updatedState.errorMessage, isNull);
      });

      test('does not clear existing profile when null is provided', () {
        final state = AdminProfileState(
          status: AdminProfileStatus.success,
          profile: admin,
        );

        final updatedState = state.copyWith(profile: null);

        expect(updatedState.profile, same(admin));
      });
    });

    group('Equatable', () {
      test('returns equal states when their properties are equal', () {
        final state1 = AdminProfileState(
          status: AdminProfileStatus.success,
          profile: admin,
          errorMessage: 'Error',
        );

        final state2 = AdminProfileState(
          status: AdminProfileStatus.success,
          profile: admin,
          errorMessage: 'Error',
        );

        expect(state1, equals(state2));
      });

      test('returns different states when their status differs', () {
        final state1 = AdminProfileState(
          status: AdminProfileStatus.loading,
          profile: admin,
        );

        final state2 = AdminProfileState(
          status: AdminProfileStatus.success,
          profile: admin,
        );

        expect(state1, isNot(equals(state2)));
      });

      test('returns different states when their profile differs', () {
        final anotherAdmin = MockAdminModel();

        final state1 = AdminProfileState(profile: admin);
        final state2 = AdminProfileState(profile: anotherAdmin);

        expect(state1, isNot(equals(state2)));
      });

      test('returns different states when their error messages differ', () {
        const state1 = AdminProfileState(
          errorMessage: 'First error',
        );

        const state2 = AdminProfileState(
          errorMessage: 'Second error',
        );

        expect(state1, isNot(equals(state2)));
      });

      test('returns correct props', () {
        final state = AdminProfileState(
          status: AdminProfileStatus.success,
          profile: admin,
          errorMessage: 'Test error',
        );

        expect(
          state.props,
          [AdminProfileStatus.success, admin, 'Test error'],
        );
      });
    });
  });
}


