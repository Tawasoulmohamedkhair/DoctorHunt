import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctordetails_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctordetails_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/screens/admin_doctor_details_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_details_actions.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_details_info_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_details_profile.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctors_error_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

void main() {
  late MockDoctorRepository repository;
  late AdminDoctorDetailsCubit cubit;

  const doctorId = 'doctor-1';

  final doctor = DoctorModel(
    id: doctorId,
    fullName: 'Dr. Ahmed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    rating: 4.8,
    reviewsCount: 120,
    fee: 15,
    isActive: true,
  );

  setUp(() {
    repository = MockDoctorRepository();
    cubit = AdminDoctorDetailsCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: TranslationProvider(
        child: BlocProvider.value(
          value: cubit,
          child: const AdminDoctorDetailsScreen(doctorId: doctorId),
        ),
      ),
    );
  }

  group('AdminDoctorDetailsScreen', () {
    testWidgets('displays loading indicator for initial state', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays loading indicator while loading', (tester) async {
      cubit.emit(
        const AdminDoctorDetailsState(status: AdminDoctorDetailsStatus.loading),
      );

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays doctor details when loading succeeds', (
      tester,
    ) async {
      when(
        () => repository.getDoctorById(doctorId),
      ).thenAnswer((_) async => doctor);

      await cubit.loadDoctor(doctorId);
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(DoctorDetailsProfile), findsOneWidget);
      expect(find.byType(DoctorDetailsInfoCard), findsOneWidget);
      expect(find.byType(DoctorDetailsActions), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsOneWidget);
    });

    testWidgets('displays error state when loading fails', (tester) async {
      when(
        () => repository.getDoctorById(doctorId),
      ).thenThrow(Exception('Network error'));

      await cubit.loadDoctor(doctorId);
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(DoctorsErrorState), findsOneWidget);

      final t = Translations.of(
        tester.element(find.byType(AdminDoctorDetailsScreen)),
      );

      expect(find.text(t.unableToLoadDoctorDetails), findsOneWidget);
    });

    testWidgets('retries loading doctor when retry is tapped', (tester) async {
      when(
        () => repository.getDoctorById(doctorId),
      ).thenThrow(Exception('Network error'));

      await cubit.loadDoctor(doctorId);
      await tester.pumpWidget(buildTestWidget());

      when(
        () => repository.getDoctorById(doctorId),
      ).thenAnswer((_) async => doctor);

      final t = Translations.of(
        tester.element(find.byType(AdminDoctorDetailsScreen)),
      );

      await tester.tap(find.text(t.retry));
      await tester.pumpAndSettle();

      verify(() => repository.getDoctorById(doctorId)).called(2);

      expect(find.byType(DoctorsErrorState), findsNothing);
      expect(find.byType(DoctorDetailsProfile), findsOneWidget);
    });

    testWidgets('displays unavailable message when doctor is null', (
      tester,
    ) async {
      cubit.emit(
        const AdminDoctorDetailsState(status: AdminDoctorDetailsStatus.success),
      );

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminDoctorDetailsScreen)),
      );

      expect(find.byType(DoctorsErrorState), findsOneWidget);
      expect(find.text(t.doctorDataUnavailable), findsOneWidget);
    });

    testWidgets(
      'does not load doctor when retry is tapped and doctor ID is not initialized',
      (tester) async {
        cubit.emit(
          const AdminDoctorDetailsState(
            status: AdminDoctorDetailsStatus.success,
          ),
        );

        await tester.pumpWidget(buildTestWidget());

        final t = Translations.of(
          tester.element(find.byType(AdminDoctorDetailsScreen)),
        );

        await tester.tap(find.text(t.retry));
        await tester.pump();

        verifyNever(() => repository.getDoctorById(any()));
      },
    );

    testWidgets('displays doctor details title in app bar', (tester) async {
      when(
        () => repository.getDoctorById(doctorId),
      ).thenAnswer((_) async => doctor);

      await cubit.loadDoctor(doctorId);
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminDoctorDetailsScreen)),
      );

      expect(find.text(t.doctorDetails), findsOneWidget);
    });

    testWidgets('pops the screen when back button is pressed', (tester) async {
      when(
        () => repository.getDoctorById(doctorId),
      ).thenAnswer((_) async => doctor);

      await cubit.loadDoctor(doctorId);

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: const AdminDoctorDetailsScreen(
                              doctorId: doctorId,
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open details'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

     await tester.tap(find.text('Open details'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();

      expect(find.text('Open details'), findsOneWidget);
    });
  });
}
