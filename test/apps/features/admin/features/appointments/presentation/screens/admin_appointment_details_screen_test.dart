import 'dart:async';

import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointment_details_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/screens/admin_appointment_details_screen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockAppointmentRepository repository;
  late AdminAppointmentDetailsCubit cubit;

  const appointmentId = 'appointment-1';

  final appointment = <String, dynamic>{
    'id': appointmentId,
    'status': 'upcoming',
    'appointment_time': '10:30:00',
    'fee_at_booking': 25,
    'patients': {
      'users': {
        'full_name': 'Mohamed Ali',
        'email': 'mohamed@example.com',
        'avatar_url': null,
      },
    },
    'doctor_availability': {
      'work_date': '2026-11-01',
      'start_time': '10:30:00',
      'shift': 'morning',
      'doctors': {
        'full_name': 'Dr. Ahmed',
        'image_url': null,
        'specialties': {'name': 'Cardiology'},
      },
      'medical_services': {'name': 'Consultation'},
    },
  };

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
    repository = MockAppointmentRepository();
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
      final completer = Completer<Map<String, dynamic>?>();

      when(
        () => repository.getAdminAppointmentById(appointmentId),
      ).thenAnswer((_) => completer.future);

      // Start from the error state without making an initial request.
      cubit.emit(
        const AdminAppointmentDetailsError('Unable to load appointment'),
      );

      await tester.pumpWidget(buildTestWidget());

      expect(cubit.state, isA<AdminAppointmentDetailsError>());

      // Tap retry.
      await tester.tap(find.text(t.retry));
      await tester.pump();

      // Verify that retry triggered a new repository request.
      verify(() => repository.getAdminAppointmentById(appointmentId)).called(1);

      expect(cubit.state, isA<AdminAppointmentDetailsLoading>());

      // Complete the pending request.
      completer.complete(appointment);

      await tester.pumpAndSettle();

      expect(cubit.state, isA<AdminAppointmentDetailsLoaded>());
    });
    testWidgets('displays patient information when loaded', (tester) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.text('mohamed@example.com'), findsOneWidget);
    });

    testWidgets('displays doctor information when loaded', (tester) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays medical service information', (tester) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Consultation'), findsOneWidget);
    });

    testWidgets('displays appointment details correctly', (tester) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentDetailsScreen)),
      );

      expect(find.text('2026-11-01'), findsOneWidget);
      expect(find.text('10:30'), findsOneWidget);
      expect(find.text('morning'), findsOneWidget);
      expect(find.text('\$25'), findsOneWidget);
      expect(find.text('upcoming'), findsOneWidget);

      expect(find.text(t.date), findsOneWidget);
      expect(find.text(t.time), findsOneWidget);
      expect(find.text(t.shift), findsOneWidget);
      expect(find.text(t.consultationFee), findsOneWidget);
      expect(find.text(t.status), findsOneWidget);
    });

    testWidgets('displays fallback values when appointment data is missing', (
      tester,
    ) async {
      cubit.emit(const AdminAppointmentDetailsLoaded({'id': appointmentId}));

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
      cubit.emit(AdminAppointmentDetailsActionLoading(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Consultation'), findsOneWidget);
    });

    testWidgets('displays fallback person icons when images are unavailable', (
      tester,
    ) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.person), findsNWidgets(2));
    });

    testWidgets('displays patient and doctor sections', (tester) async {
      cubit.emit(AdminAppointmentDetailsLoaded(appointment));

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
