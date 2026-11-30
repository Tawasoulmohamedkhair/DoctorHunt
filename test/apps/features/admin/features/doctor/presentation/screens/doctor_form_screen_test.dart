import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_management_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_medical_service_repository.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/doctorform_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/screens/doctor_form_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctors_error_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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

  const specialties = [
    SpecialtyModel(id: 'specialty-1', name: 'Cardiology'),
    SpecialtyModel(id: 'specialty-2', name: 'Neurology'),
  ];

  const doctor = DoctorModel(
    id: 'doctor-1',
    fullName: 'Dr. Ahmed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    imageUrl: null,
    rating: 4.5,
    reviewsCount: 20,
    fee: 15.0,
    isActive: true,
  );

  DoctorFormCubit createCubit() {
    return DoctorFormCubit(
      doctorRepository,
      medicalServiceRepository,
      managementRepository,
    );
  }

  setUp(() {
    doctorRepository = MockDoctorRepository();
    medicalServiceRepository = MockDoctorMedicalServiceRepository();
    managementRepository = MockDoctorManagementRepository();
  });

  void stubCreateMode() {
    when(
      () => medicalServiceRepository.getSpecialties(),
    ).thenAnswer((_) async => specialties);
  }

  void stubEditMode() {
    when(
      () => medicalServiceRepository.getSpecialties(),
    ).thenAnswer((_) async => specialties);

    when(
      () => doctorRepository.getDoctorById('doctor-1'),
    ).thenAnswer((_) async => doctor);

    when(
      () =>
          medicalServiceRepository.getMedicalServicesBySpecialty('specialty-1'),
    ).thenAnswer((_) async => []);

    when(
      () => medicalServiceRepository.getDoctorMedicalServiceIds('doctor-1'),
    ).thenAnswer((_) async => <String>[]);
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    required DoctorFormCubit cubit,
    String? doctorId,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TranslationProvider(
          child: BlocProvider.value(
            value: cubit,
            child: DoctorFormScreen(doctorId: doctorId),
          ),
        ),
      ),
    );
  }

  group('DoctorFormScreen', () {
    testWidgets('displays loading indicator initially', (tester) async {
      final cubit = createCubit();

      await pumpScreen(tester, cubit: cubit);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays create form after successful initialization', (
      tester,
    ) async {
      stubCreateMode();

      final cubit = createCubit();
      await cubit.initialize();

      await pumpScreen(tester, cubit: cubit);

      final t = Translations.of(tester.element(find.byType(DoctorFormScreen)));

      expect(find.text(t.createDoctor), findsWidgets);
      expect(find.text(t.doctorName), findsOneWidget);
      expect(find.text(t.consultationFee.toUpperCase()), findsOneWidget);
      expect(find.text(t.selectSpecialty), findsOneWidget);
      expect(find.byType(DoctorsErrorState), findsNothing);

      await cubit.close();
    });

    testWidgets('displays edit form with doctor information', (tester) async {
      stubEditMode();

      final cubit = createCubit();
      await cubit.initialize(doctorId: 'doctor-1');

      await pumpScreen(tester, cubit: cubit, doctorId: 'doctor-1');

      final t = Translations.of(tester.element(find.byType(DoctorFormScreen)));

      expect(find.text(t.editDoctor), findsOneWidget);
      expect(find.text(t.doctorName), findsOneWidget);
      expect(find.text(t.consultationFee.toUpperCase()), findsOneWidget);
      expect(find.text(t.deleteDoctor), findsOneWidget);
      expect(find.text(t.savechange), findsOneWidget);

      verify(() => doctorRepository.getDoctorById('doctor-1')).called(1);

      await cubit.close();
    });

    testWidgets('displays error state when initialization fails', (
      tester,
    ) async {
      when(
        () => medicalServiceRepository.getSpecialties(),
      ).thenAnswer((_) async => throw Exception('Failed to load specialties'));

      final cubit = createCubit();
      await cubit.initialize();

      await pumpScreen(tester, cubit: cubit);

      expect(find.byType(DoctorsErrorState), findsOneWidget);

      final t = Translations.of(tester.element(find.byType(DoctorFormScreen)));

      expect(find.text(t.retry), findsOneWidget);

      await cubit.close();
    });

    testWidgets('retries initialization when retry is tapped', (tester) async {
      var attempts = 0;

      when(() => medicalServiceRepository.getSpecialties()).thenAnswer((
        _,
      ) async {
        attempts++;

        if (attempts == 1) {
          throw Exception('Temporary error');
        }

        return specialties;
      });

      final cubit = createCubit();
      await cubit.initialize();

      await pumpScreen(tester, cubit: cubit);

      expect(find.byType(DoctorsErrorState), findsOneWidget);

      final t = Translations.of(tester.element(find.byType(DoctorFormScreen)));

      await tester.tap(find.text(t.retry));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.byType(DoctorsErrorState), findsNothing);
      expect(find.text(t.doctorName), findsOneWidget);

      await cubit.close();
    });

    testWidgets('does not display delete action in create mode', (
      tester,
    ) async {
      stubCreateMode();

      final cubit = createCubit();
      await cubit.initialize();

      await pumpScreen(tester, cubit: cubit);

      final t = Translations.of(tester.element(find.byType(DoctorFormScreen)));

      expect(find.text(t.deleteDoctor), findsNothing);

      await cubit.close();
    });

    testWidgets(
      'displays medical services empty message when no specialty is selected',
      (tester) async {
        stubCreateMode();

        final cubit = createCubit();
        await cubit.initialize();

        await pumpScreen(tester, cubit: cubit);

        expect(find.text('Please select a specialty first.'), findsOneWidget);

        await cubit.close();
      },
    );
  });
}
