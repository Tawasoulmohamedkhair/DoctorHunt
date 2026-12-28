import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/cubit/admin_appointments_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/screens/admin_appointments_screen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminAppointmentsCubit extends MockCubit<AdminAppointmentsState>
    implements AdminAppointmentsCubit {
  MockAdminAppointmentsCubit();
}

AdminAppointmentDetailsModel createAppointment({
  required String id,
  required String status,
  required String patientName,
  required String doctorName,
  required String specialtyName,
  required String workDate,
  required String appointmentTime,
  required num fee,
  required String shift,
}) {
  return AdminAppointmentDetailsModel(
    id: id,
    status: status,
    appointmentTime: appointmentTime,
    feeAtBooking: fee,
    patient: PatientDetailsModel(
      fullName: patientName,
      email: 'patient@example.com',
      phone: '123456789',
    ),
    doctor: DoctorDetailsModel(
      fullName: doctorName,
      specialtyName: specialtyName,
    ),
    availability: AppointmentAvailabilityModel(
      workDate: workDate,
      shift: shift,
      startTime: appointmentTime,
      endTime: '13:00:00',
    ),
    serviceName: 'Consultation',
  );
}

void main() {
  late MockAdminAppointmentsCubit cubit;

  final appointment1 = createAppointment(
    id: 'appointment-1',
    status: 'upcoming',
    patientName: 'Mohamed Ali',
    doctorName: 'Dr. Ahmed',
    specialtyName: 'Cardiology',
    workDate: '2026-11-01',
    appointmentTime: '10:30:00',
    fee: 25,
    shift: 'morning',
  );

  final appointment2 = createAppointment(
    id: 'appointment-2',
    status: 'completed',
    patientName: 'Sara Mohamed',
    doctorName: 'Dr. Ali',
    specialtyName: 'Dermatology',
    workDate: '2026-11-02',
    appointmentTime: '11:00:00',
    fee: 30,
    shift: 'morning',
  );

  final appointment3 = createAppointment(
    id: 'appointment-3',
    status: 'cancelled',
    patientName: 'Omar Ahmed',
    doctorName: 'Dr. Hassan',
    specialtyName: 'Neurology',
    workDate: '2026-11-03',
    appointmentTime: '12:00:00',
    fee: 20,
    shift: 'afternoon',
  );

  late List<AdminAppointmentDetailsModel> appointments;

  Widget buildTestWidget() {
    return TranslationProvider(
      child: const MaterialApp(home: AdminAppointmentsScreen()),
    );
  }

 void arrangeCubitState(
    AdminAppointmentsState state, {
    Stream<AdminAppointmentsState>? stream,
  }) {
    whenListen(
      cubit,
      stream ?? const Stream<AdminAppointmentsState>.empty(),
      initialState: state,
    );
  }

  setUp(() async {
    await getIt.reset();

    cubit = MockAdminAppointmentsCubit();

    appointments = [appointment1, appointment2, appointment3];

    when(() => cubit.getAdminAppointments()).thenAnswer((_) async {});

    when(() => cubit.cancelAppointment(any())).thenAnswer((_) async {});

    when(() => cubit.completeAppointment(any())).thenAnswer((_) async {});

    getIt.registerFactory<AdminAppointmentsCubit>(() => cubit);
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('AdminAppointmentsScreen', () {
    testWidgets('calls getAdminAppointments when screen is initialized', (
      tester,
    ) async {
      arrangeCubitState(const AdminAppointmentsInitial());

      await tester.pumpWidget(buildTestWidget());

      verify(() => cubit.getAdminAppointments()).called(1);
    });

    testWidgets('displays loading indicator while loading', (tester) async {
      arrangeCubitState(const AdminAppointmentsLoading());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

testWidgets('displays success SnackBar when appointment is completed', (
      tester,
    ) async {
      const successMessage = 'Appointment completed successfully';

      arrangeCubitState(
        AdminAppointmentsLoaded(appointments),
        stream: Stream.value(
          AdminAppointmentsLoaded(appointments, actionSuccess: successMessage),
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(successMessage), findsOneWidget);

      verify(() => cubit.clearActionMessage()).called(1);
    });

    testWidgets('displays success SnackBar when appointment is cancelled', (
      tester,
    ) async {
      const successMessage = 'Appointment cancelled successfully';

      arrangeCubitState(
        AdminAppointmentsLoaded(appointments),
        stream: Stream.value(
          AdminAppointmentsLoaded(appointments, actionSuccess: successMessage),
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(successMessage), findsOneWidget);

      verify(() => cubit.clearActionMessage()).called(1);
    });

    testWidgets('displays error SnackBar when appointment action fails', (
      tester,
    ) async {
      const errorMessage = 'Unable to cancel appointment';

      arrangeCubitState(
        AdminAppointmentsLoaded(appointments),
        stream: Stream.value(
          AdminAppointmentsLoaded(appointments, actionError: errorMessage),
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(errorMessage), findsOneWidget);

      verify(() => cubit.clearActionMessage()).called(1);
    });


    testWidgets('displays error message when loading fails', (tester) async {
      arrangeCubitState(
        const AdminAppointmentsError('Unable to load appointments'),
      );

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Unable to load appointments'), findsOneWidget);

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('displays no appointments message when list is empty', (
      tester,
    ) async {
      arrangeCubitState(const AdminAppointmentsLoaded([]));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text(t.noAppointmentsFound), findsOneWidget);
    });

    testWidgets('displays upcoming appointments by default', (tester) async {
      arrangeCubitState(AdminAppointmentsLoaded(appointments));

      await tester.pumpWidget(buildTestWidget());

      expect(find.textContaining('Dr. Ahmed'), findsOneWidget);
      expect(find.textContaining('Dr. Ali'), findsNothing);
      expect(find.textContaining('Dr. Hassan'), findsNothing);
    });

    testWidgets(
      'displays completed appointments when completed tab is selected',
      (tester) async {
        arrangeCubitState(AdminAppointmentsLoaded(appointments));

        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.text(t.completed));
        await tester.pumpAndSettle();

        expect(find.textContaining('Dr. Ali'), findsOneWidget);
        expect(find.textContaining('Dr. Ahmed'), findsNothing);
        expect(find.textContaining('Dr. Hassan'), findsNothing);
      },
    );

    testWidgets(
      'displays cancelled appointments when cancelled tab is selected',
      (tester) async {
        arrangeCubitState(AdminAppointmentsLoaded(appointments));

        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.text(t.cancelled));
        await tester.pumpAndSettle();

        expect(find.textContaining('Dr. Hassan'), findsOneWidget);
        expect(find.textContaining('Dr. Ahmed'), findsNothing);
        expect(find.textContaining('Dr. Ali'), findsNothing);
      },
    );

    testWidgets(
      'returns to upcoming appointments when upcoming tab is selected',
      (tester) async {
        arrangeCubitState(AdminAppointmentsLoaded(appointments));

        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.text(t.completed));
        await tester.pumpAndSettle();

        expect(find.textContaining('Dr. Ali'), findsOneWidget);

        await tester.tap(find.text(t.upcoming));
        await tester.pumpAndSettle();

        expect(find.textContaining('Dr. Ahmed'), findsOneWidget);
        expect(find.textContaining('Dr. Ali'), findsNothing);
      },
    );

    testWidgets('displays no appointments when selected tab has no matches', (
      tester,
    ) async {
      arrangeCubitState(AdminAppointmentsLoaded([appointment2]));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text(t.noAppointmentsFound), findsOneWidget);
    });

    testWidgets('displays appointments header', (tester) async {
      arrangeCubitState(const AdminAppointmentsLoaded([]));

      await tester.pumpWidget(buildTestWidget());

      expect(find.text(t.appointments), findsOneWidget);
    });
  });
}
