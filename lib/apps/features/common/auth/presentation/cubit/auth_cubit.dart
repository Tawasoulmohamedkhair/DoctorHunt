import 'dart:async';

import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/repository/auth_repo.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_cubit_state.dart';

class AuthCubit extends Cubit<AuthCubitState> {
  final AuthRepository _authRepository;

  late final StreamSubscription<AuthState> _authSubscription;

  AuthCubit(this._authRepository) : super(const AuthCubitState()) {
    _authSubscription = _authRepository.authStateChanges.listen(
      _handleAuthStateChange,
    );
  }

  // ---------------- SESSION RESTORATION ----------------

  Future<void> restoreSession() async {
    if (isClosed) return;

    emit(
      state.copyWith(
        status: AuthStatus.restoringSession,
        clearErrorMessage: true,
      ),
    );

    try {
      if (!_authRepository.hasCurrentUser) {
        if (isClosed) return;

        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            clearUser: true,
            isSessionChecked: true,
          ),
        );
        return;
      }

      final expectedUserId = _authRepository.currentUserId;

      final userProfile = await _authRepository.getCurrentUserProfile(
        throwIfMissing: true,
      );

      if (isClosed) return;

      if (_authRepository.currentUserId != expectedUserId) return;

      if (!_isValidUser(userProfile)) {
        await _handleInvalidSession();
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.success,
          user: userProfile,
          clearErrorMessage: true,
          isSessionChecked: true,
        ),
      );
    } on StateError {
      await _handleInvalidSession();
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.unableToCompleteSignIn,
          clearUser: true,
          isSessionChecked: true,
        ),
      );
    }
  }

  Future<void> _handleInvalidSession() async {
    try {
      if (_authRepository.hasCurrentUser) {
        await _authRepository.logOut();
      }
    } catch (_) {
      // The session may already be invalid.
    }

    if (isClosed) return;

    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isSessionChecked: true,
      ),
    );
  }

  bool _isValidUser(UserModel? user) {
    if (user == null || !user.isActive) {
      return false;
    }

    return user.role == UserRole.patient.name ||
        user.role == UserRole.admin.name;
  }

  // ---------------- AUTH STATE LISTENER ----------------

  void _handleAuthStateChange(AuthState authState) {
    if (isClosed) return;

    final currentSessionUserId = authState.session?.user.id;
    final currentUserId = state.user?.id;

    switch (authState.event) {
      case AuthChangeEvent.signedOut:
        emit(
          state.copyWith(
            status: state.status == AuthStatus.failure
                ? AuthStatus.failure
                : AuthStatus.unauthenticated,
            clearUser: true,
            isSessionChecked: true,
          ),
        );
        break;

      case AuthChangeEvent.signedIn:
        // Login and session restoration handle profile loading themselves.
        if (state.user == null &&
            state.status != AuthStatus.loading &&
            state.status != AuthStatus.restoringSession) {
          unawaited(_syncCurrentUser());
        }
        break;

      case AuthChangeEvent.tokenRefreshed:
        if (currentSessionUserId != null &&
            currentSessionUserId != currentUserId) {
          unawaited(_syncCurrentUser());
        }
        break;

      case AuthChangeEvent.userUpdated:
        if (currentSessionUserId != null) {
          unawaited(_syncCurrentUser());
        }
        break;

      default:
        break;
    }
  }

  Future<void> _syncCurrentUser() async {
    if (isClosed || !_authRepository.hasCurrentUser) return;

    final expectedUserId = _authRepository.currentUserId;

    try {
      final user = await _authRepository.getCurrentUserProfile(
        throwIfMissing: true,
      );

      if (isClosed) return;

      // Ignore stale results if the authenticated user changed.
      if (_authRepository.currentUserId != expectedUserId) return;

      if (!_isValidUser(user)) {
        await _handleInvalidSession();
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.success,
          user: user,
          clearErrorMessage: true,
          isSessionChecked: true,
        ),
      );
    } on StateError {
      if (_authRepository.currentUserId == expectedUserId) {
        await _handleInvalidSession();
      }
    } catch (_) {
      if (isClosed) return;

      if (_authRepository.currentUserId != expectedUserId) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          clearUser: true,
          errorMessage: t.unableToCompleteSignIn,
          isSessionChecked: true,
        ),
      );
    }
  }

  // ---------------- PROFILE UPDATE ----------------

  void updateCurrentUserProfile({
    required String fullName,
    required String phone,
    required String? avatarUrl,
  }) {
    final user = state.user;

    if (user == null || isClosed) return;

    emit(
      state.copyWith(
        user: UserModel(
          id: user.id,
          fullName: fullName,
          email: user.email,
          phone: phone,
          avatarUrl: avatarUrl,
          role: user.role,
          isActive: user.isActive,
        ),
      ),
    );
  }

  // ---------------- LOGIN ----------------

  Future<void> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    var authenticationCompleted = false;

    try {
      final response = await _authRepository.login(
        email: email,
        password: password,
      );

      if (isClosed) return;

      authenticationCompleted = response.user != null;

      if (!authenticationCompleted) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.failedLogin,
          ),
        );
        return;
      }

      final userProfile = await _authRepository.getCurrentUserProfile();

      if (isClosed) return;

      if (userProfile == null || !userProfile.isActive) {
        await _authRepository.logOut();

        if (isClosed) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.userProfileNotFound,
            clearUser: true,
          ),
        );
        return;
      }

      if (userProfile.role != role.name) {
        await _authRepository.logOut();

        if (isClosed) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: role == UserRole.admin
                ? t.accountNotRegisteredAsAdmin
                : t.accountNotRegisteredAsPatient,
            clearUser: true,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.success,
          user: userProfile,
          clearErrorMessage: true,
          isSessionChecked: true,
        ),
      );
    } catch (_) {
      if (authenticationCompleted && _authRepository.hasCurrentUser) {
        try {
          await _authRepository.logOut();
        } catch (_) {
          // Preserve the original authentication failure.
        }
      }

      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.unableToCompleteSignIn,
          clearUser: true,
        ),
      );
    }
  }

  // ---------------- SIGN UP ----------------

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    try {
      final response = await _authRepository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (isClosed) return;

      if (response.user != null) {
        emit(state.copyWith(status: AuthStatus.signUpSuccess));
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.failedSignup,
          ),
        );
      }
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.failedSignup,
        ),
      );
    }
  }

  // ---------------- GOOGLE SIGN IN ----------------

  Future<void> signInWithGoogle({required UserRole role}) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    var authenticationCompleted = false;

    try {
      final response = await _authRepository.signInWithGoogle();

      if (isClosed) return;

      authenticationCompleted = response.user != null;

      if (!authenticationCompleted) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.googleSigninFailed,
          ),
        );
        return;
      }

      final userProfile = await _authRepository.getCurrentUserProfile();

      if (isClosed) return;

      if (userProfile == null || !userProfile.isActive) {
        await _authRepository.logOut();

        if (isClosed) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.userProfileNotFound,
            clearUser: true,
          ),
        );
        return;
      }

      if (userProfile.role != role.name) {
        await _authRepository.logOut();

        if (isClosed) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: role == UserRole.admin
                ? t.accountNotRegisteredAsAdmin
                : t.accountNotRegisteredAsPatient,
            clearUser: true,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.success,
          user: userProfile,
          clearErrorMessage: true,
          isSessionChecked: true,
        ),
      );
    } catch (_) {
      if (authenticationCompleted && _authRepository.hasCurrentUser) {
        try {
          await _authRepository.logOut();
        } catch (_) {
          // Preserve the original authentication failure.
        }
      }

      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.googleSigninFailed,
          clearUser: true,
        ),
      );
    }
  }

  // ---------------- FORGOT PASSWORD ----------------

  Future<void> forgotPassword({required String email}) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    try {
      await _authRepository.forgotPassword(email: email.trim());

      if (isClosed) return;

      emit(state.copyWith(status: AuthStatus.forgotPasswordSuccess));
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.unableToSendPasswordResetEmail,
        ),
      );
    }
  }

  // ---------------- VERIFY RECOVERY OTP ----------------

  Future<void> verifyRecoveryCode({
    required String email,
    required String code,
  }) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    try {
      final response = await _authRepository.verifyRecoveryCode(
        email: email.trim(),
        code: code.trim(),
      );

      if (isClosed) return;

      if (response.session != null) {
        emit(state.copyWith(status: AuthStatus.verifyCodeSuccess));
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.otpnorecovery,
          ),
        );
      }
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.unableToVerifyCode,
        ),
      );
    }
  }

  // ---------------- RESET PASSWORD ----------------

  Future<void> resetPassword({required String password}) async {
    if (isClosed) return;

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    try {
      await _authRepository.resetPassword(password: password);

      if (isClosed) return;

      emit(state.copyWith(status: AuthStatus.resetPasswordSuccess));
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.unableToResetPassword,
        ),
      );
    }
  }

  Future<bool> logOut() async {
    if (isClosed) return false;

    try {
      await _authRepository.logOut();

      if (isClosed) return false;

      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          isSessionChecked: true,
          clearErrorMessage: true,
        ),
      );

      return true;
    } catch (_) {
      if (isClosed) return false;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: t.logoutFailed,
        ),
      );

      return false;
    }
  }

  // ---------------- CLOSE ----------------

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    return super.close();
  }
}
