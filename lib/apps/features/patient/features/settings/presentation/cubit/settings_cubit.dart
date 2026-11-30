import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/repository/auth_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final AuthRepository _authRepository;

  SettingsCubit(this._authRepository) : super(const SettingsState());

  Future<void> loadProfile() async {
    if (isClosed) return;

    emit(
      state.copyWith(
        profileStatus: SettingsProfileStatus.loading,
        clearProfileError: true,
      ),
    );

    try {
      final user = await _authRepository.getCurrentUserProfile();

      if (isClosed) return;

      if (user == null) {
        emit(
          state.copyWith(
            profileStatus: SettingsProfileStatus.failure,
            profileErrorCode: AppErrorCode.notFound,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          profileStatus: SettingsProfileStatus.success,
          userName: user.fullName,
          userEmail: user.email,
          avatarUrl: user.avatarUrl,
          clearAvatarUrl: user.avatarUrl == null,
          clearProfileError: true,
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed) return;

      final failure = mapAppFailure(error, stackTrace);
      failure.logDiagnostic('SettingsCubit.loadProfile');

      emit(
        state.copyWith(
          profileStatus: SettingsProfileStatus.failure,
          profileErrorCode: failure.code,
        ),
      );
    }
  }

  Future<void> logOut() async {
    if (isClosed || state.isLoggingOut) return;

    emit(state.copyWith(logoutStatus: SettingsLogoutStatus.loading));

    try {
      await _authRepository.logOut();

      if (isClosed) return;

      emit(state.copyWith(logoutStatus: SettingsLogoutStatus.success));
    } catch (error, stackTrace) {
      if (isClosed) return;

      final failure = mapAppFailure(error, stackTrace);
      failure.logDiagnostic('SettingsCubit.logOut');

      emit(state.copyWith(logoutStatus: SettingsLogoutStatus.failure));
    }
  }

  void resetLogoutStatus() {
    if (isClosed) return;

    emit(state.copyWith(logoutStatus: SettingsLogoutStatus.initial));
  }
}
