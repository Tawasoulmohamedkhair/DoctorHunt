import 'dart:async';

import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_schedule_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/select_time/presentation/cubit/selecttime_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/select_time/presentation/screen/select_time_screen.dart';
import 'package:doctor_hunt/apps/features/patient/features/select_time/presentation/widgets/select_time_schedule.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockDoctorScheduleRepository extends Mock
    implements DoctorScheduleRepository {}

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockDoctorRepository doctorRepository;
  late MockDoctorScheduleRepository scheduleRepository;
  late MockAppointmentRepository appointmentRepository;
  late GoRouter router;

  const doctorId = 'doctor-1';

  const doctor = DoctorModel(
    id: doctorId,
    fullName: 'Dr. Ahmed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    imageUrl: null,
    rating: 4.8,
    reviewsCount: 120,
    fee: 25,
    isActive: true,
  );

  setUp(() async {
    await getIt.reset();

    doctorRepository = MockDoctorRepository();
    scheduleRepository = MockDoctorScheduleRepository();
    appointmentRepository = MockAppointmentRepository();

    getIt.registerSingleton<DoctorRepository>(doctorRepository);

    getIt.registerFactory<SelectTimeCubit>(
      () => SelectTimeCubit(scheduleRepository, appointmentRepository),
    );

    when(
      () => doctorRepository.getDoctorById(doctorId),
    ).thenAnswer((_) async => doctor);

    when(
      () => scheduleRepository.getDoctorAvailabilityForMonth(
        doctorId: any(named: 'doctorId'),
        month: any(named: 'month'),
      ),
    ).thenAnswer((_) async => []);

    when(
      () => scheduleRepository.getBookedSlots(any()),
    ).thenAnswer((_) async => []);

    when(
      () => appointmentRepository.bookAppointment(
        availabilityId: any(named: 'availabilityId'),
        appointmentTime: any(named: 'appointmentTime'),
      ),
    ).thenAnswer((_) async => 'booking-1');

    router = GoRouter(
      initialLocation: '/select-time',
      routes: [
        GoRoute(
          path: '/select-time',
          builder: (context, state) {
            return const SelectTimeScreen(doctorId: doctorId);
          },
        ),
        GoRoute(
          path: '/appointments',
          builder: (context, state) {
            return const Scaffold(
              body: Center(child: Text('Appointments Page')),
            );
          },
        ),
      ],
    );
  });
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  tearDown(() async {
    router.dispose();
    await getIt.reset();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );
  }

  Map<String, dynamic> availability({
    required DateTime date,
    String id = 'availability-1',
    String startTime = '10:00:00',
    String endTime = '11:00:00',
    int duration = 30,
  }) {
    final formattedDate =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    return {
      'id': id,
      'work_date': formattedDate,
      'start_time': startTime,
      'end_time': endTime,
      'slot_duration_minutes': duration,
    };
  }

  Future<void> selectFirstAvailableDate(WidgetTester tester) async {
    final calendarFinder = find.byType(CalendarDatePicker);

    expect(calendarFinder, findsOneWidget);

    final dayFinder = find.descendant(
      of: calendarFinder,
      matching: find.text('1'),
    );

    expect(dayFinder, findsOneWidget);

    await tester.ensureVisible(dayFinder);
    await tester.tap(dayFinder);
    await tester.pumpAndSettle();
  }

  Future<void> navigateToNextMonth(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
  }

  Future<void> selectFirstAvailableTime(WidgetTester tester) async {
    final chips = find.byType(ChoiceChip);

    expect(chips, findsWidgets);

    await tester.tap(chips.first);
    await tester.pumpAndSettle();
  }

  void mockNextMonthAvailability() {
    when(
      () => scheduleRepository.getDoctorAvailabilityForMonth(
        doctorId: doctorId,
        month: any(named: 'month'),
      ),
    ).thenAnswer((invocation) async {
      final month = invocation.namedArguments[#month] as DateTime;
      final now = DateTime.now();

      if (month.year == now.year && month.month == now.month) {
        return [];
      }

      return [availability(date: DateTime(month.year, month.month, 1))];
    });
  }

  group('SelectTimeScreen', () {
    testWidgets('shows loading indicator while doctor details are loading', (
      tester,
    ) async {
      final completer = Completer<DoctorModel>();

      when(
        () => doctorRepository.getDoctorById(doctorId),
      ).thenAnswer((_) => completer.future);

      await pumpScreen(tester);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(doctor);

      await tester.pumpAndSettle();

      expect(find.text(doctor.fullName), findsOneWidget);
    });

    testWidgets('shows doctor information after successful loading', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      expect(find.text(doctor.fullName), findsOneWidget);
      expect(find.textContaining('${doctor.fee}'), findsOneWidget);

      verify(() => doctorRepository.getDoctorById(doctorId)).called(1);
    });

    testWidgets('shows error message when doctor details cannot be loaded', (
      tester,
    ) async {
      when(() => doctorRepository.getDoctorById(doctorId)).thenAnswer(
        (_) => Future<DoctorModel>.error(Exception('Doctor not found')),
      );

      await pumpScreen(tester);
      await tester.pumpAndSettle();

      expect(find.text(t.unableToLoadDoctorDetails), findsOneWidget);
      expect(find.byType(SelectTimeSchedule), findsNothing);
    });

    testWidgets('loads current month when screen is opened', (tester) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final expectedMonth = DateTime(now.year, now.month);

      verify(
        () => scheduleRepository.getDoctorAvailabilityForMonth(
          doctorId: doctorId,
          month: expectedMonth,
        ),
      ).called(1);
    });

    testWidgets('shows schedule section after doctor details load', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      expect(find.byType(SelectTimeSchedule), findsOneWidget);
      expect(find.byType(CalendarDatePicker), findsNothing);
    });

    testWidgets('loads next month when next month button is pressed', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      await navigateToNextMonth(tester);

      final now = DateTime.now();
      final nextMonth = DateTime(now.year, now.month + 1);

      verify(
        () => scheduleRepository.getDoctorAvailabilityForMonth(
          doctorId: doctorId,
          month: nextMonth,
        ),
      ).called(1);
    });

    testWidgets('loads previous month when previous month button is pressed', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      await navigateToNextMonth(tester);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final currentMonth = DateTime(now.year, now.month);

      verify(
        () => scheduleRepository.getDoctorAvailabilityForMonth(
          doctorId: doctorId,
          month: currentMonth,
        ),
      ).called(2);
    });

    testWidgets(
      'shows available dates and time slots after loading next month',
      (tester) async {
        mockNextMonthAvailability();

        await pumpScreen(tester);
        await tester.pumpAndSettle();

        await navigateToNextMonth(tester);

        expect(find.byType(CalendarDatePicker), findsOneWidget);
        expect(find.byType(ChoiceChip), findsNothing);

        await selectFirstAvailableDate(tester);

        expect(find.byType(ChoiceChip), findsWidgets);
      },
    );

    testWidgets('selects a time slot and enables booking button', (
      tester,
    ) async {
      mockNextMonthAvailability();

      await pumpScreen(tester);
      await tester.pumpAndSettle();

      await navigateToNextMonth(tester);
      await selectFirstAvailableDate(tester);
      await selectFirstAvailableTime(tester);

      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton).first,
      );

      expect(button.onPressed, isNotNull);
    });

    testWidgets('shows booking success dialog after successful booking', (
      tester,
    ) async {
      mockNextMonthAvailability();

      await pumpScreen(tester);
      await tester.pumpAndSettle();

      await navigateToNextMonth(tester);
      await selectFirstAvailableDate(tester);
      await selectFirstAvailableTime(tester);

      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(doctor.fullName), findsWidgets);
      expect(find.text(t.done), findsOneWidget);

      verify(
        () => appointmentRepository.bookAppointment(
          availabilityId: 'availability-1',
          appointmentTime: any(named: 'appointmentTime'),
        ),
      ).called(1);
    });

    testWidgets('navigates to appointments page when done is pressed', (
      tester,
    ) async {
      mockNextMonthAvailability();

      await pumpScreen(tester);
      await tester.pumpAndSettle();

      await navigateToNextMonth(tester);
      await selectFirstAvailableDate(tester);
      await selectFirstAvailableTime(tester);

      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.done));
      await tester.pumpAndSettle();

      expect(find.text('Appointments Page'), findsOneWidget);
    });

    testWidgets(
      'does not call booking repository before selecting a time slot',
      (tester) async {
        await pumpScreen(tester);
        await tester.pumpAndSettle();

        verifyNever(
          () => appointmentRepository.bookAppointment(
            availabilityId: any(named: 'availabilityId'),
            appointmentTime: any(named: 'appointmentTime'),
          ),
        );
      },
    );
  });
}
