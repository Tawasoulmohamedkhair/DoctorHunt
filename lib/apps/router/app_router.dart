
import 'dart:async';

import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routers.dart';

class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(AuthCubit authCubit) {
    _subscription = authCubit.stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthCubitState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthCubit authCubit) {
  final authRefresh = AuthRouterRefresh(authCubit);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final authState = authCubit.state;
      final location = state.matchedLocation;

      const publicRoutes = {
        '/splash',
        '/onboarding',
        '/choose-role',
        '/login',
        '/signup',
      };

      final isPublicRoute = publicRoutes.contains(location);
     

      final isAdminRoute =
          location.startsWith('/admin') || location == '/admin-profile';

      // Wait until the initial session check is complete.
      if (!authState.isSessionChecked) {
        return location == '/splash' ? null : '/splash';
      }

      final user = authState.user;

      // No valid authenticated user.
      if (user == null || !user.isActive) {
        return isPublicRoute ? null : '/choose-role';
      }

      final isPatient = user.role == UserRole.patient.name;
      final isAdmin = user.role == UserRole.admin.name;

      // Reject unsupported roles.
      if (!isPatient && !isAdmin) {
        return '/choose-role';
      }

      // Redirect authenticated users away from public routes.
      if (isPublicRoute) {
        return isAdmin ? '/admin/doctors' : '/home';
      }

      // Prevent patients from accessing admin routes.
      if (isAdminRoute && !isAdmin) {
        return '/home';
      }

      // Prevent admins from accessing patient routes.
      if (!isAdminRoute && !isPatient) {
        return '/admin/doctors';
      }

      return null;
    },
    routes: [
      $splashRoute,
      $onboardingRoute,
      $chooseRoleRoute,
      $loginRoute,
      $signUpRoute,

      // Patient
      $patientShellRoute,

      // Patient standalone routes
      $detailsRoute,
      $selectTimeRoute,
      $findDoctorsRoute,
      $popularRoute,

      // Admin standalone routes
      $adminProfileRoute,
      $createDoctorRoute,
      $editDoctorRoute,
      $adminDoctorDetailsRoute,

      // Admin shell
      $adminShellRoute,

      // Admin standalone routes
      $adminDoctorScheduleRoute,
      $adminAppointmentDetailsRoute,
      $monthlyScheduleRoute,
    ],
  );
}
