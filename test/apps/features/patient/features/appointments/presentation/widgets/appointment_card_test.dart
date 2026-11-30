import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentCubit extends MockCubit<AppointmentState>
    implements AppointmentCubit {}

class MockCubit<S> extends Mock implements Cubit<S> {}

void main() {
  late MockAppointmentCubit cubit;

  const upcomingAppointment = AppointmentModel(
    id: 'appointment-1',
    status: 'upcoming',
    doctorName: 'Dr. Ahmed',
    specialtyName: 'Cardiology',
    doctorId: 'doctor-1',
    appointmentDate: '2026-10-30',
    appointmentTime: '09:30:00',
    serviceName: 'Consultation',
    fee: 15,
    hasReview: false,
  );

  const completedAppointment = AppointmentModel(
    id: 'appointment-2',
    status: 'completed',
    doctorName: 'Dr. Sara',
    specialtyName: 'Neurology',
    doctorId: 'doctor-2',
    appointmentDate: '2026-10-25',
    appointmentTime: '14:00:00',
    serviceName: 'Follow-up',
    fee: 20,
    hasReview: false,
  );

  Widget buildTestWidget(AppointmentModel appointment) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: BlocProvider<AppointmentCubit>.value(
            value: cubit,
            child: SingleChildScrollView(
              child: AppointmentCard(appointment: appointment),
            ),
          ),
        ),
      ),
    );
  }

  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  setUp(() {
    LocaleSettings.setLocale(AppLocale.en);

    cubit = MockAppointmentCubit();
    when(() => cubit.state).thenReturn(const AppointmentInitial());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
  });

  group('AppointmentCard', () {
    testWidgets('displays doctor and appointment information', (tester) async {
      await tester.pumpWidget(buildTestWidget(upcomingAppointment));

      expect(
        find.descendant(
          of: find.byType(AppointmentCard),
          matching: find.text('Dr. Ahmed'),
        ),
        findsOneWidget,
      );

      expect(find.text('30 Oct 2026'), findsOneWidget);
      expect(find.text('09:30'), findsOneWidget);
    });

    testWidgets('shows cancel button for upcoming appointment', (tester) async {
      await tester.pumpWidget(buildTestWidget(upcomingAppointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      expect(find.text(t.cancelAppointment), findsOneWidget);
      expect(find.text(t.rateDoctor), findsNothing);
    });

    testWidgets('shows rate button for completed appointment', (tester) async {
      await tester.pumpWidget(buildTestWidget(completedAppointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      expect(find.text(t.rateDoctor), findsOneWidget);
      expect(find.text(t.cancelAppointment), findsNothing);
    });

    testWidgets('shows rated label when appointment already has a review', (
      tester,
    ) async {
      const appointment = AppointmentModel(
        id: 'appointment-3',
        status: 'completed',
        doctorName: 'Dr. Ahmed',
        specialtyName: 'Cardiology',
        hasReview: true,
      );

      await tester.pumpWidget(buildTestWidget(appointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      expect(find.text(t.rated), findsOneWidget);
      expect(find.text(t.rateDoctor), findsNothing);
    });

    testWidgets('shows details dialog when view details is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(upcomingAppointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      await tester.tap(find.text(t.viewDetails));
      await tester.pumpAndSettle();

      expect(find.text(t.appointmentDetails), findsOneWidget);

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Dr. Ahmed'),
        ),
        findsOneWidget,
      );

      expect(find.text('30 Oct 2026'), findsOneWidget);
      expect(find.text('09:30'), findsOneWidget);
    });

    testWidgets('shows confirmation dialog when cancel is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(upcomingAppointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      await tester.tap(find.text(t.cancelAppointment));
      await tester.pumpAndSettle();

      expect(find.text(t.cancelAppointmentQuestion), findsOneWidget);
      expect(find.text(t.confirmCancelAppointment), findsOneWidget);
      expect(find.text(t.keepAppointment), findsOneWidget);
    });

    testWidgets('closes cancellation dialog when keep is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(upcomingAppointment));

      final t = Translations.of(tester.element(find.byType(AppointmentCard)));

      await tester.tap(find.text(t.cancelAppointment));
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.keepAppointment));
      await tester.pumpAndSettle();

      expect(find.text(t.cancelAppointmentQuestion), findsNothing);
      verifyNever(() => cubit.cancelAppointment(any()));
    });

    testWidgets('shows em dash when service and fee are missing', (
      tester,
    ) async {
      const appointment = AppointmentModel(
        id: 'appointment-4',
        status: 'cancelled',
        doctorName: 'Dr. Ahmed',
        specialtyName: 'Cardiology',
        hasReview: false,
      );

      await tester.pumpWidget(buildTestWidget(appointment));

      // Date, time, service, and fee are all missing.
      expect(find.text('—'), findsNWidgets(3));
    });
  });
}
