import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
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

void main() {
  late MockAdminAppointmentsCubit cubit;

  final appointment1 = <String, dynamic>{
    'id': 'appointment-1',
    'status': 'upcoming',
    'appointment_time': '10:30:00',
    'fee_at_booking': 25,
    'patients': {
      'users': {'full_name': 'Mohamed Ali', 'avatar_url': null},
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

  final appointment2 = <String, dynamic>{
    'id': 'appointment-2',
    'status': 'completed',
    'appointment_time': '11:00:00',
    'fee_at_booking': 30,
    'patients': {
      'users': {'full_name': 'Sara Mohamed', 'avatar_url': null},
    },
    'doctor_availability': {
      'work_date': '2026-11-02',
      'start_time': '11:00:00',
      'shift': 'morning',
      'doctors': {
        'full_name': 'Dr. Ali',
        'image_url': null,
        'specialties': {'name': 'Dermatology'},
      },
      'medical_services': {'name': 'Consultation'},
    },
  };

  final appointment3 = <String, dynamic>{
    'id': 'appointment-3',
    'status': 'cancelled',
    'appointment_time': '12:00:00',
    'fee_at_booking': 20,
    'patients': {
      'users': {'full_name': 'Omar Ahmed', 'avatar_url': null},
    },
    'doctor_availability': {
      'work_date': '2026-11-03',
      'start_time': '12:00:00',
      'shift': 'afternoon',
      'doctors': {
        'full_name': 'Dr. Hassan',
        'image_url': null,
        'specialties': {'name': 'Neurology'},
      },
      'medical_services': {'name': 'Consultation'},
    },
  };

  final appointments = <Map<String, dynamic>>[
    appointment1,
    appointment2,
    appointment3,
  ];

  Widget buildTestWidget() {
    return TranslationProvider(
      child: const MaterialApp(home: AdminAppointmentsScreen()),
    );
  }

  void arrangeCubitState(AdminAppointmentsState state) {
    whenListen(
      cubit,
      const Stream<AdminAppointmentsState>.empty(),
      initialState: state,
    );
  }

  setUp(() async {
    await getIt.reset();

    cubit = MockAdminAppointmentsCubit();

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
