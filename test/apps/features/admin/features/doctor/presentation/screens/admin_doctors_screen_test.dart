import 'dart:async';

import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_management_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_medical_service_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctors_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctors_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/screens/admin_doctors_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/admin_doctor_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockDoctorMedicalServiceRepository extends Mock
    implements DoctorMedicalServiceRepository {}

class MockDoctorManagementRepository extends Mock
    implements DoctorManagementRepository {}

void main() {
  late MockDoctorRepository doctorRepository;
  late MockDoctorMedicalServiceRepository medicalServiceRepository;
  late MockDoctorManagementRepository managementRepository;
  late AdminDoctorsCubit cubit;

  const cardiology = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

  const dermatology = SpecialtyModel(id: 'specialty-2', name: 'Dermatology');

  const doctor1 = DoctorModel(
    id: 'doctor-1',
    fullName: 'Ahmed Mohamed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    rating: 4.8,
    reviewsCount: 120,
    fee: 15,
    isActive: true,
  );

  const doctor2 = DoctorModel(
    id: 'doctor-2',
    fullName: 'Sara Ali',
    specialtyId: 'specialty-2',
    specialtyName: 'Dermatology',
    rating: 4.5,
    reviewsCount: 80,
    fee: 20,
    isActive: false,
  );

  final doctors = [doctor1, doctor2];
  final specialties = [cardiology, dermatology];

  setUp(() {
    doctorRepository = MockDoctorRepository();
    medicalServiceRepository = MockDoctorMedicalServiceRepository();
    managementRepository = MockDoctorManagementRepository();

    cubit = AdminDoctorsCubit(
      doctorRepository,
      managementRepository,
      medicalServiceRepository,
    );

    if (getIt.isRegistered<AdminDoctorsCubit>()) {
      getIt.unregister<AdminDoctorsCubit>();
    }

    getIt.registerFactory<AdminDoctorsCubit>(() => cubit);

    when(() => doctorRepository.getDoctors()).thenAnswer((_) async => doctors);

    when(
      () => medicalServiceRepository.getSpecialties(),
    ).thenAnswer((_) async => specialties);
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }

    if (getIt.isRegistered<AdminDoctorsCubit>()) {
      getIt.unregister<AdminDoctorsCubit>();
    }
  });

  Widget buildTestWidget() {
    return TranslationProvider(
      child: const MaterialApp(home: AdminDoctorsScreen()),
    );
  }

  Widget buildRouterTestWidget() {
    final router = GoRouter(
      initialLocation: '/admin/doctors',
      routes: [
        GoRoute(
          path: '/admin/doctors',
          builder: (_, _) => const AdminDoctorsScreen(),
        ),
        GoRoute(
          path: '/admin/doctors/create',
          builder: (_, _) =>
              const Scaffold(body: Text('Create Doctor Destination')),
        ),
        GoRoute(
          path: '/admin/doctors/:doctorId',
          builder: (_, state) => Scaffold(
            body: Text('Doctor Details: ${state.pathParameters['doctorId']}'),
          ),
        ),
      ],
    );

    return TranslationProvider(child: MaterialApp.router(routerConfig: router));
  }

  group('AdminDoctorsScreen', () {
    group('Loading state', () {
      testWidgets('displays loading indicator while doctors are loading', (
        tester,
      ) async {
        final doctorsCompleter = Completer<List<DoctorModel>>();
        final specialtiesCompleter = Completer<List<SpecialtyModel>>();

        when(
          () => doctorRepository.getDoctors(),
        ).thenAnswer((_) => doctorsCompleter.future);

        when(
          () => medicalServiceRepository.getSpecialties(),
        ).thenAnswer((_) => specialtiesCompleter.future);

        await tester.pumpWidget(buildTestWidget());

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        doctorsCompleter.complete(doctors);
        specialtiesCompleter.complete(specialties);

        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsNWidgets(2));
      });
    });

    group('Success state', () {
      testWidgets('displays doctors after successful loading', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsNWidgets(2));
        expect(find.text(doctor1.fullName), findsOneWidget);
        expect(find.text(doctor2.fullName), findsOneWidget);
      });

      testWidgets('displays doctor statistics', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('1'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
      });

      testWidgets('displays doctor rating and reviews count', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('4.8'), findsOneWidget);
        expect(find.text('(120)'), findsOneWidget);

        expect(find.text('4.5'), findsOneWidget);
        expect(find.text('(80)'), findsOneWidget);
      });

      testWidgets('displays the add doctor floating action button', (
        tester,
      ) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.byIcon(Icons.add), findsOneWidget);
      });
    });

    group('Failure state', () {
      testWidgets('displays error state when initial loading fails', (
        tester,
      ) async {
        when(
          () => doctorRepository.getDoctors(),
        ).thenThrow(Exception('Network error'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final t = Translations.of(
          tester.element(find.byType(AdminDoctorsScreen)),
        );

        expect(find.text(t.error), findsOneWidget);
        expect(find.text(t.unabletoloaddoctors), findsOneWidget);
        expect(find.text(t.retry), findsOneWidget);

        expect(find.byType(AdminDoctorCard), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
      });

      testWidgets('retries loading when retry button is pressed', (
        tester,
      ) async {
        when(
          () => doctorRepository.getDoctors(),
        ).thenThrow(Exception('Network error'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        when(
          () => doctorRepository.getDoctors(),
        ).thenAnswer((_) async => doctors);

        final t = Translations.of(
          tester.element(find.byType(AdminDoctorsScreen)),
        );

        await tester.tap(find.text(t.retry));
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsNWidgets(2));
        verify(() => doctorRepository.getDoctors()).called(2);
      });
    });

    group('Empty state', () {
      testWidgets('displays empty state when no doctors are available', (
        tester,
      ) async {
        when(() => doctorRepository.getDoctors()).thenAnswer((_) async => []);

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final t = Translations.of(
          tester.element(find.byType(AdminDoctorsScreen)),
        );

        expect(find.text(t.nodoctorsyet), findsOneWidget);
        expect(find.text(t.nodoctorsyetmessage), findsOneWidget);

        expect(find.byType(AdminDoctorCard), findsNothing);
      });

      testWidgets('does not display specialty tabs when doctors are empty', (
        tester,
      ) async {
        when(() => doctorRepository.getDoctors()).thenAnswer((_) async => []);

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.textContaining('(2)'), findsNothing);
      });
    });

    group('Search', () {
      testWidgets('filters doctors by first name', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Ahmed');

        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsOneWidget);
        expect(find.text(doctor1.fullName), findsOneWidget);
        expect(find.text(doctor2.fullName), findsNothing);
      });

      testWidgets('filters doctors by specialty name', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Dermatology');

        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsOneWidget);
        expect(find.text(doctor2.fullName), findsOneWidget);
        expect(find.text(doctor1.fullName), findsNothing);
      });

      testWidgets('displays no results state when search has no matches', (
        tester,
      ) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'UnknownDoctor');

        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        final t = Translations.of(
          tester.element(find.byType(AdminDoctorsScreen)),
        );

        expect(find.byType(AdminDoctorCard), findsNothing);
        expect(find.text(t.nodoctorfound), findsOneWidget);
        expect(find.text(t.nodoctoematch), findsOneWidget);
      });

      testWidgets('search is case insensitive', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'ahmed');

        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsOneWidget);
        expect(find.text(doctor1.fullName), findsOneWidget);
      });
    });

    group('Specialty filtering', () {
      testWidgets('filters doctors when a specialty is selected', (
        tester,
      ) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final specialtyTab = find.textContaining('(1)').first;

        await tester.tap(specialtyTab);
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsOneWidget);
      });
    });

    group('Refresh', () {
      testWidgets('shows refreshing indicator while refreshing', (
        tester,
      ) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final screenCubit = tester
            .element(find.byType(AdminDoctorCard).first)
            .read<AdminDoctorsCubit>();

        expect(identical(screenCubit, cubit), isTrue);

        final doctorsCompleter = Completer<List<DoctorModel>>();
        final specialtiesCompleter = Completer<List<SpecialtyModel>>();

        when(
          () => doctorRepository.getDoctors(),
        ).thenAnswer((_) => doctorsCompleter.future);

        when(
          () => medicalServiceRepository.getSpecialties(),
        ).thenAnswer((_) => specialtiesCompleter.future);

        final refreshFuture = screenCubit.loadDoctors(isRefresh: true);

        expect(screenCubit.state.status, AdminDoctorsStatus.refreshing);

        await tester.pump();
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);

        doctorsCompleter.complete(doctors);
        specialtiesCompleter.complete(specialties);

        await refreshFuture;
        await tester.pumpAndSettle();

        expect(screenCubit.state.status, AdminDoctorsStatus.success);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.byType(AdminDoctorCard), findsNWidgets(2));
      });

      testWidgets('keeps existing doctors when refresh fails', (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        when(
          () => doctorRepository.getDoctors(),
        ).thenThrow(Exception('Network error'));

        await cubit.loadDoctors(isRefresh: true);
        await tester.pumpAndSettle();

        expect(find.byType(AdminDoctorCard), findsNWidgets(2));
        expect(find.text(doctor1.fullName), findsOneWidget);
        expect(find.text(doctor2.fullName), findsOneWidget);
      });
    });

    group('Navigation', () {
      testWidgets('opens create doctor route when add button is pressed', (
        tester,
      ) async {
        await tester.pumpWidget(buildRouterTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        expect(find.text('Create Doctor Destination'), findsOneWidget);
      });

      testWidgets('opens doctor details route when a doctor is tapped', (
        tester,
      ) async {
        await tester.pumpWidget(buildRouterTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.text(doctor1.fullName));
        await tester.pumpAndSettle();

        expect(find.text('Doctor Details: doctor-1'), findsOneWidget);
      });
    });
  });
}
