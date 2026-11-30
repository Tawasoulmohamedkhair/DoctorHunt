import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FavoritesState', () {
    test('uses default values when created', () {
      const state = FavoritesState();

      expect(state.doctorIds, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.errorCode, isNull);
    });

    test('checks whether a doctor is favorite', () {
      const state = FavoritesState(doctorIds: {'doctor-1', 'doctor-2'});

      expect(state.isFavorite('doctor-1'), isTrue);
      expect(state.isFavorite('doctor-2'), isTrue);
      expect(state.isFavorite('doctor-3'), isFalse);
    });

    test('copyWith updates doctor IDs', () {
      const state = FavoritesState(doctorIds: {'doctor-1'});

      final updatedState = state.copyWith(doctorIds: {'doctor-2'});

      expect(updatedState.doctorIds, {'doctor-2'});
      expect(updatedState.isLoading, isFalse);
      expect(updatedState.errorCode, isNull);
    });

    test('copyWith updates loading state', () {
      const state = FavoritesState();

      final updatedState = state.copyWith(isLoading: true);

      expect(updatedState.isLoading, isTrue);
    });

    test('copyWith updates error code', () {
      const state = FavoritesState();

      final updatedState = state.copyWith(errorCode: AppErrorCode.network);

      expect(updatedState.errorCode, AppErrorCode.network);
    });

    test('copyWith preserves existing values when arguments are omitted', () {
      const state = FavoritesState(
        doctorIds: {'doctor-1'},
        isLoading: true,
        errorCode: AppErrorCode.network,
      );

      final updatedState = state.copyWith(isLoading: false);

      expect(updatedState.doctorIds, {'doctor-1'});
      expect(updatedState.isLoading, isFalse);
      expect(updatedState.errorCode, AppErrorCode.network);
    });

    test('copyWith clears error when clearError is true', () {
      const state = FavoritesState(errorCode: AppErrorCode.network);

      final updatedState = state.copyWith(clearError: true);

      expect(updatedState.errorCode, isNull);
    });

    test('states with the same properties are equal', () {
      const state1 = FavoritesState(doctorIds: {'doctor-1'}, isLoading: false);

      const state2 = FavoritesState(doctorIds: {'doctor-1'}, isLoading: false);

      expect(state1, equals(state2));
    });

    test('states with different properties are not equal', () {
      const state1 = FavoritesState(doctorIds: {'doctor-1'});

      const state2 = FavoritesState(doctorIds: {'doctor-2'});

      expect(state1, isNot(equals(state2)));
    });
  });
}
