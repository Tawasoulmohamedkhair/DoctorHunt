import 'dart:async';

import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/repository/auth_repo.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockAuthResponse extends Mock implements AuthResponse {}

class MockSupabaseUser extends Mock implements User {}

class MockSession extends Mock implements Session {}

class MockUserResponse extends Mock implements UserResponse {}

void main() {
  late MockAuthRepository repository;
  late AuthCubit cubit;
  late StreamController<AuthState> authStateController;

  const patient = UserModel(
    id: 'patient-1',
    fullName: 'Ahmed Mohamed',
    email: 'patient@test.com',
    role: 'patient',
    isActive: true,
  );

  const admin = UserModel(
    id: 'admin-1',
    fullName: 'Admin User',
    email: 'admin@test.com',
    role: 'admin',
    isActive: true,
  );

  const inactivePatient = UserModel(
    id: 'patient-1',
    fullName: 'Inactive User',
    role: 'patient',
    isActive: false,
  );

  MockAuthResponse createAuthResponse({bool hasUser = true}) {
    final response = MockAuthResponse();

    when(() => response.user).thenReturn(hasUser ? MockSupabaseUser() : null);

    return response;
  }

  MockAuthResponse createRecoveryResponse({bool hasSession = true}) {
    final response = MockAuthResponse();

    when(() => response.session).thenReturn(hasSession ? MockSession() : null);

    return response;
  }

  void stubAuthenticatedPatient() {
    when(() => repository.hasCurrentUser).thenReturn(true);
    when(() => repository.currentUserId).thenReturn(patient.id);

    when(
      () => repository.getCurrentUserProfile(throwIfMissing: true),
    ).thenAnswer((_) async => patient);
  }

  setUp(() {
    repository = MockAuthRepository();
    authStateController = StreamController<AuthState>.broadcast(sync: true);

    when(
      () => repository.authStateChanges,
    ).thenAnswer((_) => authStateController.stream);

    when(() => repository.hasCurrentUser).thenReturn(false);
    when(() => repository.currentUserId).thenReturn(null);

    cubit = AuthCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
    await authStateController.close();
  });

  group('AuthCubit', () {
    group('initial state', () {
      test('has the correct initial values', () {
        expect(cubit.state.status, AuthStatus.initial);
        expect(cubit.state.user, isNull);
        expect(cubit.state.errorMessage, isNull);
        expect(cubit.state.isSessionChecked, isFalse);
      });
    });

    group('restoreSession', () {
      test('sets unauthenticated when there is no current user', () async {
        when(() => repository.hasCurrentUser).thenReturn(false);

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);

        verifyNever(
          () => repository.getCurrentUserProfile(
            throwIfMissing: any(named: 'throwIfMissing'),
          ),
        );
      });
      test('does not log out a new session after stale StateError', () async {
        var currentUserId = patient.id;

        final profileCompleter = Completer<UserModel?>();
        final profileRequested = Completer<void>();

        when(() => repository.hasCurrentUser).thenReturn(true);

        when(() => repository.currentUserId).thenAnswer((_) => currentUserId);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) {
          profileRequested.complete();
          return profileCompleter.future;
        });

        when(() => repository.logOut()).thenAnswer((_) async {});

        final restoreFuture = cubit.restoreSession();

        await profileRequested.future;

        currentUserId = 'patient-2';

        profileCompleter.completeError(
          StateError('The previous profile was not found'),
        );

        await restoreFuture;

        expect(cubit.state.status, AuthStatus.restoringSession);
        expect(cubit.state.user, isNull);

        verifyNever(() => repository.logOut());
      });

      test('restores a valid patient session', () async {
        stubAuthenticatedPatient();

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).called(1);

        verifyNever(() => repository.logOut());
      });

      test('restores a valid admin session', () async {
        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(admin.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) async => admin);

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, admin);
        expect(cubit.state.user?.role, UserRole.admin.name);
        expect(cubit.state.isSessionChecked, isTrue);
      });

      test('logs out when the user profile is inactive', () async {
        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(inactivePatient.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) async => inactivePatient);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when the user role is unsupported', () async {
        const unsupportedUser = UserModel(
          id: 'user-1',
          fullName: 'Unsupported User',
          role: 'doctor',
          isActive: true,
        );

        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(unsupportedUser.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) async => unsupportedUser);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when the profile is missing', () async {
        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(patient.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenThrow(StateError('The current user profile was not found.'));

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(() => repository.logOut()).called(1);
      });

      test('handles logout failure during invalid session handling', () async {
        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(inactivePatient.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) async => inactivePatient);

        when(() => repository.logOut()).thenThrow(Exception('Logout failed'));

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);
      });

      test('emits failure when an unexpected error occurs', () async {
        when(() => repository.hasCurrentUser).thenReturn(true);
        when(() => repository.currentUserId).thenReturn(patient.id);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenThrow(Exception('Unexpected error'));

        await cubit.restoreSession();

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);
      });
    });

    group('auth state listener', () {
      test('handles signedOut event', () async {
        authStateController.add(
          const AuthState(AuthChangeEvent.signedOut, null),
        );

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);
      });
      test(
        'ignores older profile sync when a newer sync completes first',
        () async {
          const updatedPatient = UserModel(
            id: 'patient-1',
            fullName: 'Updated Ahmed',
            email: 'patient@test.com',
            role: 'patient',
            isActive: true,
          );

          final firstProfile = Completer<UserModel?>();
          final secondProfile = Completer<UserModel?>();
          final firstRequested = Completer<void>();
          final secondRequested = Completer<void>();

          var requestCount = 0;

          when(() => repository.hasCurrentUser).thenReturn(true);
          when(() => repository.currentUserId).thenReturn(patient.id);

          when(
            () => repository.getCurrentUserProfile(throwIfMissing: true),
          ).thenAnswer((_) {
            requestCount++;

            if (requestCount == 1) {
              firstRequested.complete();
              return firstProfile.future;
            }

            secondRequested.complete();
            return secondProfile.future;
          });

          final session = MockSession();
          final supabaseUser = MockSupabaseUser();

          when(() => session.user).thenReturn(supabaseUser);
          when(() => supabaseUser.id).thenReturn(patient.id);

          authStateController.add(
            AuthState(AuthChangeEvent.userUpdated, session),
          );
          await firstRequested.future;

          authStateController.add(
            AuthState(AuthChangeEvent.userUpdated, session),
          );
          await secondRequested.future;

          secondProfile.complete(updatedPatient);
          await Future<void>.delayed(Duration.zero);

          expect(cubit.state.user, updatedPatient);

          firstProfile.complete(patient);
          await Future<void>.delayed(Duration.zero);

          expect(cubit.state.user, updatedPatient);
        },
      );

      test('preserves failure status after signedOut event', () async {
        // A signedOut event should not turn an existing failure
        // into an unauthenticated state.
        //
        // The public logout operation is used here to exercise
        // the failure state without calling the protected emit method.
        when(() => repository.logOut()).thenThrow(Exception('Logout failed'));

        await cubit.logOut();

        expect(cubit.state.status, AuthStatus.failure);

        authStateController.add(
          const AuthState(AuthChangeEvent.signedOut, null),
        );

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);
      });

      test('syncs user after signedIn when state has no user', () async {
        stubAuthenticatedPatient();

        final session = MockSession();
        final supabaseUser = MockSupabaseUser();

        when(() => session.user).thenReturn(supabaseUser);
        when(() => supabaseUser.id).thenReturn(patient.id);

        authStateController.add(AuthState(AuthChangeEvent.signedIn, session));

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
        expect(cubit.state.isSessionChecked, isTrue);
      });

      test('does not sync signedIn while login is loading', () async {
        final loginResponse = Completer<AuthResponse>();

        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) => loginResponse.future);

        final loginFuture = cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.loading);

        final session = MockSession();
        final supabaseUser = MockSupabaseUser();

        when(() => session.user).thenReturn(supabaseUser);
        when(() => supabaseUser.id).thenReturn(patient.id);

        authStateController.add(AuthState(AuthChangeEvent.signedIn, session));

        await Future<void>.delayed(Duration.zero);

        verifyNever(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        );

        loginResponse.complete(createAuthResponse(hasUser: false));

        await loginFuture;

        expect(cubit.state.status, AuthStatus.failure);
      });

      test('syncs user after userUpdated event', () async {
        stubAuthenticatedPatient();

        final session = MockSession();
        final supabaseUser = MockSupabaseUser();

        when(() => session.user).thenReturn(supabaseUser);
        when(() => supabaseUser.id).thenReturn(patient.id);

        authStateController.add(
          AuthState(AuthChangeEvent.userUpdated, session),
        );

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
      });
      test('syncs user after tokenRefreshed event', () async {
        stubAuthenticatedPatient();

        final session = MockSession();
        final supabaseUser = MockSupabaseUser();

        when(() => session.user).thenReturn(supabaseUser);
        when(() => supabaseUser.id).thenReturn(patient.id);

        authStateController.add(
          AuthState(AuthChangeEvent.tokenRefreshed, session),
        );

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).called(1);
      });
      test('ignores stale profile result when current user changes', () async {
        var currentUserId = patient.id;

        final profileCompleter = Completer<UserModel?>();
        final profileRequested = Completer<void>();

        when(() => repository.hasCurrentUser).thenReturn(true);

        when(() => repository.currentUserId).thenAnswer((_) => currentUserId);

        when(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).thenAnswer((_) {
          if (!profileRequested.isCompleted) {
            profileRequested.complete();
          }

          return profileCompleter.future;
        });

        final session = MockSession();
        final supabaseUser = MockSupabaseUser();

        when(() => session.user).thenReturn(supabaseUser);
        when(() => supabaseUser.id).thenReturn(patient.id);

        authStateController.add(AuthState(AuthChangeEvent.signedIn, session));

        await profileRequested.future;

        // Simulate switching to another authenticated user.
        currentUserId = 'patient-2';

        profileCompleter.complete(patient);

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, AuthStatus.initial);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isFalse);

        verify(
          () => repository.getCurrentUserProfile(throwIfMissing: true),
        ).called(1);
      });
    });

    group('updateCurrentUserProfile', () {
      test('does not update profile when user is null', () {
        cubit.updateCurrentUserProfile(
          fullName: 'Updated Name',
          phone: '99999999',
          avatarUrl: 'https://example.com/avatar.png',
        );

        expect(cubit.state.user, isNull);
        expect(cubit.state.status, AuthStatus.initial);
      });

      test('updates profile while preserving other user properties', () async {
        stubAuthenticatedPatient();
        await cubit.restoreSession();

        cubit.updateCurrentUserProfile(
          fullName: 'Updated Ahmed',
          phone: '99999999',
          avatarUrl: 'https://example.com/avatar.png',
        );

        expect(cubit.state.user?.id, patient.id);
        expect(cubit.state.user?.fullName, 'Updated Ahmed');
        expect(cubit.state.user?.email, patient.email);
        expect(cubit.state.user?.phone, '99999999');
        expect(cubit.state.user?.avatarUrl, 'https://example.com/avatar.png');
        expect(cubit.state.user?.role, patient.role);
        expect(cubit.state.user?.isActive, patient.isActive);
      });
    });

    group('login', () {
      test('emits success for a valid patient login', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => patient);

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
        expect(cubit.state.isSessionChecked, isTrue);

        verify(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).called(1);
      });

      test('emits success for a valid admin login', () async {
        when(
          () => repository.login(email: 'admin@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => admin);

        await cubit.login(
          email: 'admin@test.com',
          password: 'password',
          role: UserRole.admin,
        );

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, admin);
      });
      test(
        'keeps the latest login result when login requests overlap',
        () async {
          final firstProfile = Completer<UserModel?>();
          final firstProfileRequested = Completer<void>();

          var currentUserId = patient.id;
          var profileRequestCount = 0;

          when(() => repository.currentUserId).thenAnswer((_) => currentUserId);

          when(
            () =>
                repository.login(email: 'first@test.com', password: 'password'),
          ).thenAnswer((_) async {
            currentUserId = patient.id;
            return createAuthResponse();
          });

          when(
            () =>
                repository.login(email: 'admin@test.com', password: 'password'),
          ).thenAnswer((_) async {
            currentUserId = admin.id;
            return createAuthResponse();
          });

          when(() => repository.getCurrentUserProfile()).thenAnswer((_) {
            profileRequestCount++;

            if (profileRequestCount == 1) {
              firstProfileRequested.complete();
              return firstProfile.future;
            }

            return Future<UserModel?>.value(admin);
          });

          final firstLogin = cubit.login(
            email: 'first@test.com',
            password: 'password',
            role: UserRole.patient,
          );

          await firstProfileRequested.future;

          final secondLogin = cubit.login(
            email: 'admin@test.com',
            password: 'password',
            role: UserRole.admin,
          );

          firstProfile.complete(patient);

          await firstLogin;
          await secondLogin;

          expect(cubit.state.status, AuthStatus.success);
          expect(cubit.state.user, admin);
          expect(cubit.state.user?.role, UserRole.admin.name);

          verify(
            () =>
                repository.login(email: 'first@test.com', password: 'password'),
          ).called(1);

          verify(
            () =>
                repository.login(email: 'admin@test.com', password: 'password'),
          ).called(1);
        },
      );
      test('emits failure when authentication response has no user', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse(hasUser: false));

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verifyNever(() => repository.getCurrentUserProfile());
      });

      test('logs out when profile is missing', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => null);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when profile is inactive', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => inactivePatient);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when role does not match selected role', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => admin);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('emits failure when repository login throws', () async {
        when(
          () =>
              repository.login(email: 'patient@test.com', password: 'password'),
        ).thenThrow(Exception('Login failed'));

        await cubit.login(
          email: 'patient@test.com',
          password: 'password',
          role: UserRole.patient,
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
      });

      test(
        'logs out after unexpected error following authentication',
        () async {
          when(
            () => repository.login(
              email: 'patient@test.com',
              password: 'password',
            ),
          ).thenAnswer((_) async => createAuthResponse());

          when(() => repository.hasCurrentUser).thenReturn(true);

          when(
            () => repository.getCurrentUserProfile(),
          ).thenThrow(Exception('Profile request failed'));

          when(() => repository.logOut()).thenAnswer((_) async {});

          await cubit.login(
            email: 'patient@test.com',
            password: 'password',
            role: UserRole.patient,
          );

          expect(cubit.state.status, AuthStatus.failure);
          expect(cubit.state.user, isNull);

          verify(() => repository.logOut()).called(1);
        },
      );
    });

    group('signUp', () {
      test('emits signUpSuccess when response contains a user', () async {
        when(
          () => repository.signUp(
            email: 'new@test.com',
            password: 'password',
            fullName: 'New User',
          ),
        ).thenAnswer((_) async => createAuthResponse());

        await cubit.signUp(
          email: 'new@test.com',
          password: 'password',
          fullName: 'New User',
        );

        expect(cubit.state.status, AuthStatus.signUpSuccess);
        expect(cubit.state.user, isNull);
      });

      test('emits failure when response has no user', () async {
        when(
          () => repository.signUp(
            email: 'new@test.com',
            password: 'password',
            fullName: 'New User',
          ),
        ).thenAnswer((_) async => createAuthResponse(hasUser: false));

        await cubit.signUp(
          email: 'new@test.com',
          password: 'password',
          fullName: 'New User',
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
      });

      test('emits failure when repository signUp throws', () async {
        when(
          () => repository.signUp(
            email: 'new@test.com',
            password: 'password',
            fullName: 'New User',
          ),
        ).thenThrow(Exception('Signup failed'));

        await cubit.signUp(
          email: 'new@test.com',
          password: 'password',
          fullName: 'New User',
        );

        expect(cubit.state.status, AuthStatus.failure);
      });
    });

    group('signInWithGoogle', () {
      test('emits success for a valid patient', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => patient);

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, patient);
        expect(cubit.state.isSessionChecked, isTrue);
      });

      test('emits success for a valid admin', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => admin);

        await cubit.signInWithGoogle(role: UserRole.admin);

        expect(cubit.state.status, AuthStatus.success);
        expect(cubit.state.user, admin);
      });

      test('emits failure when Google response has no user', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse(hasUser: false));

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verifyNever(() => repository.getCurrentUserProfile());
      });

      test('logs out when profile is missing', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => null);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when profile is inactive', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => inactivePatient);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('logs out when role does not match selected role', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenAnswer((_) async => createAuthResponse());

        when(
          () => repository.getCurrentUserProfile(),
        ).thenAnswer((_) async => admin);

        when(() => repository.logOut()).thenAnswer((_) async {});

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('emits failure when Google sign in throws', () async {
        when(
          () => repository.signInWithGoogle(),
        ).thenThrow(Exception('Google sign in failed'));

        await cubit.signInWithGoogle(role: UserRole.patient);

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
      });

      test(
        'logs out after unexpected error following authentication',
        () async {
          when(
            () => repository.signInWithGoogle(),
          ).thenAnswer((_) async => createAuthResponse());

          when(() => repository.hasCurrentUser).thenReturn(true);

          when(
            () => repository.getCurrentUserProfile(),
          ).thenThrow(Exception('Profile request failed'));

          when(() => repository.logOut()).thenAnswer((_) async {});

          await cubit.signInWithGoogle(role: UserRole.patient);

          expect(cubit.state.status, AuthStatus.failure);
          expect(cubit.state.user, isNull);

          verify(() => repository.logOut()).called(1);
        },
      );
    });

    group('forgotPassword', () {
      test('emits forgotPasswordSuccess on success', () async {
        when(
          () => repository.forgotPassword(email: 'patient@test.com'),
        ).thenAnswer((_) async {});

        await cubit.forgotPassword(email: 'patient@test.com');

        expect(cubit.state.status, AuthStatus.forgotPasswordSuccess);

        verify(
          () => repository.forgotPassword(email: 'patient@test.com'),
        ).called(1);
      });

      test('trims email before calling repository', () async {
        when(
          () => repository.forgotPassword(email: 'patient@test.com'),
        ).thenAnswer((_) async {});

        await cubit.forgotPassword(email: '  patient@test.com  ');

        verify(
          () => repository.forgotPassword(email: 'patient@test.com'),
        ).called(1);

        expect(cubit.state.status, AuthStatus.forgotPasswordSuccess);
      });

      test('emits failure when repository throws', () async {
        when(
          () => repository.forgotPassword(email: 'patient@test.com'),
        ).thenThrow(Exception('Reset email failed'));

        await cubit.forgotPassword(email: 'patient@test.com');

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
      });
    });

    group('verifyRecoveryCode', () {
      test('emits verifyCodeSuccess when response has a session', () async {
        when(
          () => repository.verifyRecoveryCode(
            email: 'patient@test.com',
            code: '123456',
          ),
        ).thenAnswer((_) async => createRecoveryResponse());

        await cubit.verifyRecoveryCode(
          email: 'patient@test.com',
          code: '123456',
        );

        expect(cubit.state.status, AuthStatus.verifyCodeSuccess);
      });

      test('trims email and code before calling repository', () async {
        when(
          () => repository.verifyRecoveryCode(
            email: 'patient@test.com',
            code: '123456',
          ),
        ).thenAnswer((_) async => createRecoveryResponse());

        await cubit.verifyRecoveryCode(
          email: '  patient@test.com  ',
          code: '  123456  ',
        );

        verify(
          () => repository.verifyRecoveryCode(
            email: 'patient@test.com',
            code: '123456',
          ),
        ).called(1);

        expect(cubit.state.status, AuthStatus.verifyCodeSuccess);
      });

      test('emits failure when response has no session', () async {
        when(
          () => repository.verifyRecoveryCode(
            email: 'patient@test.com',
            code: '123456',
          ),
        ).thenAnswer((_) async => createRecoveryResponse(hasSession: false));

        await cubit.verifyRecoveryCode(
          email: 'patient@test.com',
          code: '123456',
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, isNull);
      });

      test('emits failure when repository throws', () async {
        when(
          () => repository.verifyRecoveryCode(
            email: 'patient@test.com',
            code: '123456',
          ),
        ).thenThrow(Exception('Invalid recovery code'));

        await cubit.verifyRecoveryCode(
          email: 'patient@test.com',
          code: '123456',
        );

        expect(cubit.state.status, AuthStatus.failure);
      });
    });

    group('resetPassword', () {
      test('emits resetPasswordSuccess on success', () async {
        when(
          () => repository.resetPassword(password: 'new-password'),
        ).thenAnswer((_) async => MockUserResponse());

        await cubit.resetPassword(password: 'new-password');

        expect(cubit.state.status, AuthStatus.resetPasswordSuccess);

        verify(
          () => repository.resetPassword(password: 'new-password'),
        ).called(1);
      });

      test('emits failure when repository throws', () async {
        when(
          () => repository.resetPassword(password: 'new-password'),
        ).thenThrow(Exception('Password reset failed'));

        await cubit.resetPassword(password: 'new-password');

        expect(cubit.state.status, AuthStatus.failure);
      });
    });

    group('logOut', () {
      test('returns true and clears the user on success', () async {
        when(() => repository.logOut()).thenAnswer((_) async {});

        stubAuthenticatedPatient();
        await cubit.restoreSession();

        expect(cubit.state.user, patient);

        final result = await cubit.logOut();

        expect(result, isTrue);
        expect(cubit.state.status, AuthStatus.unauthenticated);
        expect(cubit.state.user, isNull);
        expect(cubit.state.isSessionChecked, isTrue);
        expect(cubit.state.errorMessage, isNull);

        verify(() => repository.logOut()).called(1);
      });

      test('returns false and emits failure when logout throws', () async {
        stubAuthenticatedPatient();
        await cubit.restoreSession();

        when(() => repository.logOut()).thenThrow(Exception('Logout failed'));

        final result = await cubit.logOut();

        expect(result, isFalse);
        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.user, patient);
      });
    });
  });
  group('close', () {
    test('cancels auth state subscription when cubit is closed', () async {
      expect(authStateController.hasListener, isTrue);

      await cubit.close();

      expect(cubit.isClosed, isTrue);
      expect(authStateController.hasListener, isFalse);
    });
  });
}
