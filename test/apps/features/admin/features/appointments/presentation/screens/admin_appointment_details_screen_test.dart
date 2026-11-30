import 'dart:async';

import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/screens/admin_appointment_details_screen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminAppointmentRepository extends Mock
    implements AdminAppointmentRepository {}

void main() {
  late MockAdminAppointmentRepository repository;
  late AdminAppointmentDetailsCubit cubit;

  const appointmentId = 'appointment-1';

  const appointment = AdminAppointmentDetailsModel(
    id: appointmentId,
    status: 'upcoming',
    appointmentTime: '10:30:00',
    feeAtBooking: 25,
    patient: PatientDetailsModel(
      fullName: 'Mohamed Ali',
      email: 'mohamed@example.com',
      phone: '123456789',
    ),
    doctor: DoctorDetailsModel(
      fullName: 'Dr. Ahmed',
      specialtyName: 'Cardiology',
    ),
    availability: AppointmentAvailabilityModel(
      workDate: '2026-11-01',
      startTime: '10:30:00',
      shift: 'morning',
      endTime: '13:00:00',
    ),
    serviceName: 'Consultation',
  );

  const incompleteAppointment = AdminAppointmentDetailsModel(
    id: appointmentId,
    status: 'upcoming',
    patient: PatientDetailsModel(fullName: '', email: '', phone: ''),
    doctor: DoctorDetailsModel(fullName: '', specialtyName: ''),
    availability: AppointmentAvailabilityModel(),
  );

  Widget buildTestWidget() {
    return TranslationProvider(
      child: MaterialApp(
        home: BlocProvider<AdminAppointmentDetailsCubit>.value(
          value: cubit,
          child: const AdminAppointmentDetailsScreen(
            appointmentId: appointmentId,
          ),
        ),
      ),
    );
  }

  setUp(() {
    repository = MockAdminAppointmentRepository();
    cubit = AdminAppointmentDetailsCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('AdminAppointmentDetailsScreen', () {
    testWidgets('displays app bar title', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text(t.appointmentDetails), findsOneWidget);
    });

    testWidgets('displays loading indicator for initial state', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays loading indicator for loading state', (tester) async {
      cubit.emit(const AdminAppointmentDetailsLoading());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays error message and retry button', (tester) async {
      cubit.emit(
        const AdminAppointmentDetailsError('Unable to load appointment'),
      );

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Unable to load appointment'), findsOneWidget);
      expect(find.text(t.retry), findsOneWidget);
    });

    testWidgets('calls loadAppointment when retry button is tapped', (
      tester,
    ) async {
      final completer = Completer<AdminAppointmentDetailsModel?>();

      when(
        () => repository.getAppointmentById(appointmentId),
      ).thenAnswer((_) => completer.future);

      cubit.emit(
        const AdminAppointmentDetailsError('Unable to load appointment'),
      );

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(cubit.state, isA<AdminAppointmentDetailsError>());

      await tester.tap(find.text(t.retry));
      await tester.pump();

      verify(() => repository.getAppointmentById(appointmentId)).called(1);

      expect(cubit.state, isA<AdminAppointmentDetailsLoading>());

      completer.complete(appointment);

      await tester.pumpAndSettle();

      expect(cubit.state, isA<AdminAppointmentDetailsLoaded>());
    });

    testWidgets('displays patient information when loaded', (tester) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.text('mohamed@example.com'), findsOneWidget);
    });

    testWidgets('displays doctor information when loaded', (tester) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays localized medical service information', (
      tester,
    ) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text(t.medicalConsultation), findsOneWidget);
    });

    testWidgets('displays appointment details correctly', (tester) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text('2026-11-01'), findsOneWidget);
      expect(find.text('10:30'), findsOneWidget);
      expect(find.text(t.morning), findsOneWidget);
      expect(find.text('OMR 25.000'), findsOneWidget);
      expect(find.text(t.upcoming), findsOneWidget);
      expect(find.text(t.date), findsOneWidget);
      expect(find.text(t.time), findsOneWidget);
      expect(find.text(t.shift), findsOneWidget);
      expect(find.text(t.consultationFee), findsOneWidget);
      expect(find.text(t.status), findsOneWidget);
    });

    testWidgets('displays fallback values when appointment data is missing', (
      tester,
    ) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(incompleteAppointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text(t.unknownPatient), findsOneWidget);
      expect(find.text(t.unknownDoctor), findsOneWidget);
      expect(find.text(t.notAvailable), findsAtLeastNWidgets(1));
    });

    testWidgets('displays action loading state with appointment details', (
      tester,
    ) async {
      cubit.emit(const AdminAppointmentDetailsActionLoading(appointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text(t.medicalConsultation), findsOneWidget);
    });

    testWidgets('displays fallback person icons when images are unavailable', (
      tester,
    ) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.person), findsNWidgets(2));
    });

    testWidgets('displays patient and doctor sections', (tester) async {
      cubit.emit(const AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text(t.patient), findsOneWidget);
      expect(find.text(t.doctor), findsOneWidget);
      expect(find.text(t.appointmentDetails), findsWidgets);
    });
  });
}
