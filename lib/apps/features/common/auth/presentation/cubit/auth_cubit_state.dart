import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:equatable/equatable.dart';

enum AuthStatus {
  initial,
  restoringSession,
  unauthenticated,
  loading,
  success,
  failure,
  forgotPasswordSuccess,
  verifyCodeSuccess,
  resetPasswordSuccess,
  signUpSuccess,
}

class AuthCubitState extends Equatable {
  final AuthStatus status;
  final String? errorMessage;
  final UserModel? user;
  final bool isSessionChecked;

  const AuthCubitState({
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.user,
    this.isSessionChecked = false,
  });

  AuthCubitState copyWith({
    AuthStatus? status,
    String? errorMessage,
    UserModel? user,
    bool clearErrorMessage = false,
    bool clearUser = false,
    bool? isSessionChecked,
  }) {
    return AuthCubitState(
      status: status ?? this.status,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      user: clearUser ? null : user ?? this.user,
      isSessionChecked: isSessionChecked ?? this.isSessionChecked,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, user, isSessionChecked];
}
