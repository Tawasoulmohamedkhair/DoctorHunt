import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/helper/app_error_localization.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/screens/appointments_screen.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentCubit extends MockCubit<AppointmentState>
    implements AppointmentCubit {}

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

  const cancelledAppointment = AppointmentModel(
    id: 'appointment-3',
    status: 'cancelled',
    doctorName: 'Dr. Mohamed',
    specialtyName: 'Dermatology',
    doctorId: 'doctor-3',
    appointmentDate: '2026-10-20',
    appointmentTime: '11:00:00',
    serviceName: 'Consultation',
    fee: 10,
    hasReview: false,
  );

  Future<void> setupCubit(AppointmentState state) async {
    await getIt.reset();

    cubit = MockAppointmentCubit();

    when(() => cubit.state).thenReturn(state);
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.getMyAppointments()).thenAnswer((_) async {});

    getIt.registerFactory<AppointmentCubit>(() => cubit);
  }

  Widget buildTestWidget() {
    return TranslationProvider(
      child: const MaterialApp(home: AppointmentsScreen()),
    );
  }

  setUp(() async {
    await setupCubit(const AppointmentInitial());
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('AppointmentsScreen', () {
    testWidgets('shows loading indicator for initial state', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      verify(() => cubit.getMyAppointments()).called(1);
    });

    testWidgets('shows loading indicator for loading state', (tester) async {
      await setupCubit(const AppointmentLoading());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows localized error message and retry button', (
      tester,
    ) async {
      await setupCubit(const AppointmentError(AppErrorCode.unexpected));

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);
      final errorMessage = localizeAppError(context, AppErrorCode.unexpected);

      expect(find.text(errorMessage), findsOneWidget);
      expect(find.text(t.tryAgain), findsOneWidget);
    });

    testWidgets('calls getMyAppointments when retry is tapped', (tester) async {
      await setupCubit(const AppointmentError(AppErrorCode.unexpected));

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);

      await tester.tap(find.text(t.tryAgain));
      await tester.pump();

      verify(() => cubit.getMyAppointments()).called(2);
    });

    testWidgets('shows upcoming appointments by default', (tester) async {
      await setupCubit(
        const AppointmentLoaded([
          upcomingAppointment,
          completedAppointment,
          cancelledAppointment,
        ]),
      );

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Dr. Sara'), findsNothing);
      expect(find.text('Dr. Mohamed'), findsNothing);
    });

    testWidgets('shows completed appointments when completed tab is tapped', (
      tester,
    ) async {
      await setupCubit(
        const AppointmentLoaded([
          upcomingAppointment,
          completedAppointment,
          cancelledAppointment,
        ]),
      );

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);

      await tester.tap(find.text(t.completed));
      await tester.pumpAndSettle();

      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(find.text('Dr. Sara'), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsNothing);
      expect(find.text('Dr. Mohamed'), findsNothing);
    });

    testWidgets('shows cancelled appointments when cancelled tab is tapped', (
      tester,
    ) async {
      await setupCubit(
        const AppointmentLoaded([
          upcomingAppointment,
          completedAppointment,
          cancelledAppointment,
        ]),
      );

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);

      await tester.tap(find.text(t.cancelled));
      await tester.pumpAndSettle();

      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(find.text('Dr. Mohamed'), findsOneWidget);
      expect(find.text('Dr. Ahmed'), findsNothing);
      expect(find.text('Dr. Sara'), findsNothing);
    });

    testWidgets('shows empty message when there are no upcoming appointments', (
      tester,
    ) async {
      await setupCubit(const AppointmentLoaded([completedAppointment]));

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);

      expect(find.text(t.noUpcomingAppointments), findsOneWidget);
      expect(find.byType(AppointmentCard), findsNothing);
    });

    testWidgets(
      'shows empty message when there are no completed appointments',
      (tester) async {
        await setupCubit(const AppointmentLoaded([upcomingAppointment]));

        await tester.pumpWidget(buildTestWidget());

        final context = tester.element(find.byType(AppointmentsScreen));
        final t = Translations.of(context);

        await tester.tap(find.text(t.completed));
        await tester.pumpAndSettle();

        expect(find.text(t.noCompletedAppointments), findsOneWidget);
        expect(find.byType(AppointmentCard), findsNothing);
      },
    );

    testWidgets(
      'shows empty message when there are no cancelled appointments',
      (tester) async {
        await setupCubit(const AppointmentLoaded([upcomingAppointment]));

        await tester.pumpWidget(buildTestWidget());

        final context = tester.element(find.byType(AppointmentsScreen));
        final t = Translations.of(context);

        await tester.tap(find.text(t.cancelled));
        await tester.pumpAndSettle();

        expect(find.text(t.noCancelledAppointments), findsOneWidget);
        expect(find.byType(AppointmentCard), findsNothing);
      },
    );

    testWidgets('shows empty message when appointments list is empty', (
      tester,
    ) async {
      await setupCubit(const AppointmentLoaded([]));

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(AppointmentsScreen));
      final t = Translations.of(context);

      expect(find.text(t.noUpcomingAppointments), findsOneWidget);
    });
  });
}
