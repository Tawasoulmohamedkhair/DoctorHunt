import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthCubitState', () {
    group('constructor', () {
      test('has initial values by default', () {
        const state = AuthCubitState();

        expect(state.status, AuthStatus.initial);
        expect(state.errorMessage, isNull);
        expect(state.user, isNull);
        expect(state.isSessionChecked, isFalse);
      });

      test('accepts custom values', () {
        const user = UserModel(
          id: 'user-123',
          fullName: 'Test Patient',
          email: 'test@example.com',
          role: 'patient',
          isActive: true,
        );

        const state = AuthCubitState(
          status: AuthStatus.success,
          errorMessage: 'Test error',
          user: user,
          isSessionChecked: true,
        );

        expect(state.status, AuthStatus.success);
        expect(state.errorMessage, 'Test error');
        expect(state.user, same(user));
        expect(state.isSessionChecked, isTrue);
      });
    });

    group('session statuses', () {
      test('supports restoringSession status', () {
        const state = AuthCubitState(
          status: AuthStatus.restoringSession,
        );

        expect(state.status, AuthStatus.restoringSession);
      });

      test('supports unauthenticated status', () {
        const state = AuthCubitState(
          status: AuthStatus.unauthenticated,
          isSessionChecked: true,
        );

        expect(state.status, AuthStatus.unauthenticated);
        expect(state.isSessionChecked, isTrue);
      });
    });

    group('copyWith', () {
      test('updates status and preserves other values', () {
        const state = AuthCubitState(
          status: AuthStatus.failure,
          errorMessage: 'Login failed',
        );

        final updatedState = state.copyWith(
          status: AuthStatus.loading,
        );

        expect(updatedState.status, AuthStatus.loading);
        expect(updatedState.errorMessage, 'Login failed');
        expect(updatedState.user, isNull);
        expect(updatedState.isSessionChecked, isFalse);
      });

      test('updates errorMessage', () {
        const state = AuthCubitState();

        final updatedState = state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Invalid credentials',
        );

        expect(updatedState.status, AuthStatus.failure);
        expect(updatedState.errorMessage, 'Invalid credentials');
      });

      test('updates user', () {
        const user = UserModel(
          id: 'user-123',
          fullName: 'Test Patient',
          email: 'test@example.com',
          role: 'patient',
          isActive: true,
        );

        const state = AuthCubitState();

        final updatedState = state.copyWith(
          status: AuthStatus.success,
          user: user,
        );

        expect(updatedState.status, AuthStatus.success);
        expect(updatedState.user, same(user));
      });

      test('updates isSessionChecked', () {
        const state = AuthCubitState();

        final updatedState = state.copyWith(
          isSessionChecked: true,
        );

        expect(updatedState.isSessionChecked, isTrue);
      });

      test('preserves isSessionChecked when not provided', () {
        const state = AuthCubitState(
          isSessionChecked: true,
        );

        final updatedState = state.copyWith(
          status: AuthStatus.success,
        );

        expect(updatedState.isSessionChecked, isTrue);
      });

      test('clears errorMessage when clearErrorMessage is true', () {
        const state = AuthCubitState(
          errorMessage: 'Login failed',
        );

        final updatedState = state.copyWith(
          clearErrorMessage: true,
        );

        expect(updatedState.errorMessage, isNull);
      });

      test('clears user when clearUser is true', () {
        const user = UserModel(
          id: 'user-123',
          fullName: 'Test Patient',
          role: 'patient',
          isActive: true,
        );

        const state = AuthCubitState(
          user: user,
        );

        final updatedState = state.copyWith(
          clearUser: true,
        );

        expect(updatedState.user, isNull);
      });

      test('does not modify the original state', () {
        const state = AuthCubitState(
          status: AuthStatus.initial,
          isSessionChecked: false,
        );

        final updatedState = state.copyWith(
          status: AuthStatus.success,
          isSessionChecked: true,
        );

        expect(state.status, AuthStatus.initial);
        expect(state.isSessionChecked, isFalse);

        expect(updatedState.status, AuthStatus.success);
        expect(updatedState.isSessionChecked, isTrue);
      });
    });

    group('Equatable', () {
      test('states with the same values are equal', () {
        const state1 = AuthCubitState(
          status: AuthStatus.loading,
          errorMessage: 'Loading',
          isSessionChecked: false,
        );

        const state2 = AuthCubitState(
          status: AuthStatus.loading,
          errorMessage: 'Loading',
          isSessionChecked: false,
        );

        expect(state1, equals(state2));
        expect(state1.hashCode, state2.hashCode);
      });

      test('states with different statuses are not equal', () {
        const state1 = AuthCubitState(
          status: AuthStatus.initial,
        );

        const state2 = AuthCubitState(
          status: AuthStatus.loading,
        );

        expect(state1, isNot(equals(state2)));
      });

      test('states with different isSessionChecked values are not equal', () {
        const state1 = AuthCubitState(
          status: AuthStatus.unauthenticated,
          isSessionChecked: false,
        );

        const state2 = AuthCubitState(
          status: AuthStatus.unauthenticated,
          isSessionChecked: true,
        );

        expect(state1, isNot(equals(state2)));
      });

      test('states with different users are not equal', () {
        const state1 = AuthCubitState(
          user: UserModel(
            id: 'user-123',
            fullName: 'Ahmed',
            role: 'patient',
            isActive: true,
          ),
        );

        const state2 = AuthCubitState(
          user: UserModel(
            id: 'user-456',
            fullName: 'Sara',
            role: 'patient',
            isActive: true,
          ),
        );

        expect(state1, isNot(equals(state2)));
      });

      test('props contains all state fields', () {
        const state = AuthCubitState();

        expect(state.props, [
          AuthStatus.initial,
          null,
          null,
          false,
        ]);
      });
    });
  });
}
