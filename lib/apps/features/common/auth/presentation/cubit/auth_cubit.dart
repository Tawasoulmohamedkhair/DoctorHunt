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

  Future<void> _sessionQueue = Future<void>.value();

  int _sessionOperationId = 0;
  int _profileSyncRequestId = 0;

  AuthCubit(this._authRepository) : super(const AuthCubitState()) {
    _authSubscription = _authRepository.authStateChanges.listen(
      _handleAuthStateChange,
    );
  }

  int _beginSessionOperation() {
    _profileSyncRequestId++;
    return ++_sessionOperationId;
  }

  bool _isCurrentSessionOperation(int operationId) {
    return !isClosed && operationId == _sessionOperationId;
  }

  bool _isExpectedUser(String? expectedUserId) {
    return expectedUserId == null ||
        _authRepository.currentUserId == expectedUserId;
  }

  Future<T> _enqueueSessionOperation<T>(Future<T> Function() operation) {
    final completer = Completer<T>();

    _sessionQueue = _sessionQueue.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });

    return completer.future;
  }

  // ---------------- SESSION RESTORATION ----------------

  Future<void> restoreSession() {
    if (isClosed) return Future<void>.value();

    final operationId = _beginSessionOperation();

    emit(
      state.copyWith(
        status: AuthStatus.restoringSession,
        clearErrorMessage: true,
      ),
    );

    return _enqueueSessionOperation(() async {
      if (!_isCurrentSessionOperation(operationId)) return;

      String? expectedUserId;

      try {
        if (!_authRepository.hasCurrentUser) {
          if (!_isCurrentSessionOperation(operationId)) return;

          emit(
            state.copyWith(
              status: AuthStatus.unauthenticated,
              clearUser: true,
              isSessionChecked: true,
            ),
          );
          return;
        }

        expectedUserId = _authRepository.currentUserId;

        final userProfile = await _authRepository.getCurrentUserProfile(
          throwIfMissing: true,
        );

        if (!_isCurrentSessionOperation(operationId)) return;

        if (_authRepository.currentUserId != expectedUserId) return;

        if (!_isValidUser(userProfile)) {
          await _handleInvalidSession(
            expectedUserId: expectedUserId,
            operationId: operationId,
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
      } on StateError {
        if (!_isCurrentSessionOperation(operationId)) return;

        if (_authRepository.currentUserId != expectedUserId) return;

        await _handleInvalidSession(
          expectedUserId: expectedUserId,
          operationId: operationId,
        );
      } catch (_) {
        if (!_isCurrentSessionOperation(operationId)) return;

        if (_authRepository.currentUserId != expectedUserId) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.unableToCompleteSignIn,
            clearUser: true,
            isSessionChecked: true,
          ),
        );
      }
    });
  }

  Future<void> _handleInvalidSession({
    required String? expectedUserId,
    required int operationId,
  }) async {
    if (!_isCurrentSessionOperation(operationId)) return;

    if (_authRepository.currentUserId != expectedUserId) return;

    try {
      if (_authRepository.hasCurrentUser) {
        await _authRepository.logOut();
      }
    } catch (_) {
      // The session may already be invalid.
    }

    if (!_isCurrentSessionOperation(operationId)) return;

    final currentUserId = _authRepository.currentUserId;

    if (currentUserId != null && currentUserId != expectedUserId) return;

    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isSessionChecked: true,
      ),
    );
  }

  Future<void> _logoutAfterAuthFailure({
    required String? expectedUserId,
    required int operationId,
  }) async {
    if (!_isCurrentSessionOperation(operationId)) return;

    if (!_isExpectedUser(expectedUserId)) return;

    try {
      await _authRepository.logOut();
    } catch (_) {
      // Preserve the original authentication failure.
    }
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
        _profileSyncRequestId++;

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
        if (state.user == null &&
            state.status != AuthStatus.loading &&
            state.status != AuthStatus.restoringSession) {
          unawaited(_syncCurrentUser());
        }
        break;

      case AuthChangeEvent.tokenRefreshed:
        if (state.status == AuthStatus.loading ||
            state.status == AuthStatus.restoringSession) {
          break;
        }

        if (currentSessionUserId != null &&
            currentSessionUserId != currentUserId) {
          unawaited(_syncCurrentUser());
        }
        break;

      case AuthChangeEvent.userUpdated:
        if (state.status == AuthStatus.loading ||
            state.status == AuthStatus.restoringSession) {
          break;
        }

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
    final sessionOperationId = _sessionOperationId;
    final requestId = ++_profileSyncRequestId;

    bool isCurrentRequest() {
      return !isClosed &&
          requestId == _profileSyncRequestId &&
          sessionOperationId == _sessionOperationId &&
          _authRepository.currentUserId == expectedUserId;
    }

    try {
      final user = await _authRepository.getCurrentUserProfile(
        throwIfMissing: true,
      );

      if (!isCurrentRequest()) return;

      if (!_isValidUser(user)) {
        final operationId = _beginSessionOperation();

        await _enqueueSessionOperation(
          () => _handleInvalidSession(
            expectedUserId: expectedUserId,
            operationId: operationId,
          ),
        );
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
      if (!isCurrentRequest()) return;

      final operationId = _beginSessionOperation();

      await _enqueueSessionOperation(
        () => _handleInvalidSession(
          expectedUserId: expectedUserId,
          operationId: operationId,
        ),
      );
    } catch (_) {
      if (!isCurrentRequest()) return;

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
  }) {
    if (isClosed) return Future<void>.value();

    final operationId = _beginSessionOperation();

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    return _enqueueSessionOperation(() async {
      if (!_isCurrentSessionOperation(operationId)) return;

      var authenticationCompleted = false;
      String? expectedUserId;

      try {
        final response = await _authRepository.login(
          email: email,
          password: password,
        );

        if (!_isCurrentSessionOperation(operationId)) return;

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

        expectedUserId = _authRepository.currentUserId;

        final userProfile = await _authRepository.getCurrentUserProfile();

        if (!_isCurrentSessionOperation(operationId)) return;

        if (!_isExpectedUser(expectedUserId)) return;

        if (userProfile == null || !userProfile.isActive) {
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );

          if (!_isCurrentSessionOperation(operationId)) return;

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
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );

          if (!_isCurrentSessionOperation(operationId)) return;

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
        if (!_isCurrentSessionOperation(operationId)) return;

        if (authenticationCompleted && _authRepository.hasCurrentUser) {
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );
        }

        if (!_isCurrentSessionOperation(operationId)) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.unableToCompleteSignIn,
            clearUser: true,
          ),
        );
      }
    });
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

  Future<void> signInWithGoogle({required UserRole role}) {
    if (isClosed) return Future<void>.value();

    final operationId = _beginSessionOperation();

    emit(state.copyWith(status: AuthStatus.loading, clearErrorMessage: true));

    return _enqueueSessionOperation(() async {
      if (!_isCurrentSessionOperation(operationId)) return;

      var authenticationCompleted = false;
      String? expectedUserId;

      try {
        final response = await _authRepository.signInWithGoogle();

        if (!_isCurrentSessionOperation(operationId)) return;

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

        expectedUserId = _authRepository.currentUserId;

        final userProfile = await _authRepository.getCurrentUserProfile();

        if (!_isCurrentSessionOperation(operationId)) return;

        if (!_isExpectedUser(expectedUserId)) return;

        if (userProfile == null || !userProfile.isActive) {
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );

          if (!_isCurrentSessionOperation(operationId)) return;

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
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );

          if (!_isCurrentSessionOperation(operationId)) return;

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
        if (!_isCurrentSessionOperation(operationId)) return;

        if (authenticationCompleted && _authRepository.hasCurrentUser) {
          await _logoutAfterAuthFailure(
            expectedUserId: expectedUserId,
            operationId: operationId,
          );
        }

        if (!_isCurrentSessionOperation(operationId)) return;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.googleSigninFailed,
            clearUser: true,
          ),
        );
      }
    });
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

  // ---------------- LOG OUT ----------------

  Future<bool> logOut() {
    if (isClosed) return Future<bool>.value(false);

    final operationId = _beginSessionOperation();

    return _enqueueSessionOperation(() async {
      if (!_isCurrentSessionOperation(operationId)) return false;

      try {
        await _authRepository.logOut();

        if (!_isCurrentSessionOperation(operationId)) return false;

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
        if (!_isCurrentSessionOperation(operationId)) return false;

        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: t.logoutFailed,
          ),
        );

        return false;
      }
    });
  }

  // ---------------- CLOSE ----------------

  @override
  Future<void> close() async {
    _sessionOperationId++;
    _profileSyncRequestId++;

    await _authSubscription.cancel();

    return super.close();
  }
}
