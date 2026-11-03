import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/screen/admin_doctor_schedule_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_draft_actions.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScheduleCubit extends MockCubit<ScheduleState>
    implements ScheduleCubit {}

void main() {
  late MockScheduleCubit cubit;

  const doctorId = 'doctor-1';

  final now = DateTime.now();
  final currentMonth = DateTime(now.year, now.month, 1);

  final service = DoctorServiceModel(
    medicalServiceId: 'service-1',
    name: 'Cardiology',
    isActive: true,
  );

  final operatingHour = ClinicOperatingHoursModel(
    dayOfWeek: currentMonth.weekday % 7,
    shift: 'morning',
    startTime: '08:00:00',
    endTime: '12:00:00',
    isOpen: true,
  );

  final schedule = DoctorScheduleModel(
    id: 'schedule-1',
    doctorId: doctorId,
    monthStart: currentMonth,
    version: 1,
    status: 'draft',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final availability = ScheduleAvailabilityModel(
    id: 'availability-1',
    scheduleId: 'schedule-1',
    doctorId: doctorId,
    medicalServiceId: 'service-1',
    workDate: currentMonth,
    shift: 'morning',
    startTime: '08:00:00',
    endTime: '12:00:00',
    slotDurationMinutes: 30,
  );

  ScheduleState buildLoadedState({
    ScheduleStatus status = ScheduleStatus.loaded,
    DoctorScheduleModel? selectedSchedule,
    List<ScheduleAvailabilityModel> rows = const [],
    List<DoctorServiceModel>? services,
    List<ClinicOperatingHoursModel>? hours,
    String? errorMessage,
  }) {
    return ScheduleState(
      status: status,
      selectedMonth: currentMonth,
      schedule: selectedSchedule,
      availability: rows,
      services: services ?? [service],
      operatingHours: hours ?? [operatingHour],
      errorMessage: errorMessage,
    );
  }

  Widget buildTestWidget() {
    return TranslationProvider(
      child: MaterialApp(
        home: BlocProvider<ScheduleCubit>.value(
          value: cubit,
          child: const AdminDoctorScheduleScreen(doctorId: doctorId),
        ),
      ),
    );
  }

  setUp(() {
    cubit = MockScheduleCubit();

    when(
      () => cubit.loadMonth(
        doctorId: any(named: 'doctorId'),
        month: any(named: 'month'),
      ),
    ).thenAnswer((_) async {});
  });

  group('AdminDoctorScheduleScreen', () {
    testWidgets('displays loading indicator initially', (tester) async {
      when(() => cubit.state).thenReturn(const ScheduleState());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('loads the current month after the first frame', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(const ScheduleState());

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      verify(
        () => cubit.loadMonth(
          doctorId: doctorId,
          month: any(named: 'month'),
        ),
      ).called(1);
    });

    testWidgets('displays loading indicator while loading schedule', (
      tester,
    ) async {
      when(
        () => cubit.state,
      ).thenReturn(const ScheduleState(status: ScheduleStatus.loading));

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays error and retry button when loading fails', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const ScheduleState(
          status: ScheduleStatus.failure,
          errorMessage: 'Unable to load schedule',
        ),
      );

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Unable to load schedule'), findsOneWidget);
      expect(find.text(t.retry), findsOneWidget);
    });

    testWidgets('retry button calls loadMonth again', (tester) async {
      when(() => cubit.state).thenReturn(
        const ScheduleState(
          status: ScheduleStatus.failure,
          errorMessage: 'Unable to load schedule',
        ),
      );

      await tester.pumpWidget(buildTestWidget());

      final retryFinder = find.byType(ElevatedButton);
      expect(retryFinder, findsOneWidget);

      await tester.tap(retryFinder);
      await tester.pump();

      verify(
        () => cubit.loadMonth(
          doctorId: doctorId,
          month: any(named: 'month'),
        ),
      ).called(2);
    });

    testWidgets('displays month selector after successful loading', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(buildLoadedState());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('displays schedule content after successful loading', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(buildLoadedState());

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(ListView), findsOneWidget);
    });
    testWidgets('shows draft actions for an unpublished schedule', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        buildLoadedState(selectedSchedule: schedule, rows: [availability]),
      );

      await tester.pumpWidget(buildTestWidget());

      final actionsFinder = find.byType(ScheduleDraftActions);

      await tester.scrollUntilVisible(
        actionsFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(actionsFinder, findsOneWidget);
    });
    testWidgets('disables month navigation while saving schedule', (
      tester,
    ) async {
      when(
        () => cubit.state,
      ).thenReturn(buildLoadedState(status: ScheduleStatus.saving));

      await tester.pumpWidget(buildTestWidget());

      final previousButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_left),
      );

      final nextButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_right),
      );

      expect(previousButton.onPressed, isNull);
      expect(nextButton.onPressed, isNull);
    });
    testWidgets('shows loading indicator while schedule is loading', (
      tester,
    ) async {
      when(
        () => cubit.state,
      ).thenReturn(buildLoadedState(status: ScheduleStatus.loading));

      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
    testWidgets('shows published schedule information', (tester) async {
      final publishedSchedule = DoctorScheduleModel(
        id: 'schedule-1',
        doctorId: doctorId,
        monthStart: currentMonth,
        version: 1,
        status: 'published',
        publishedAt: DateTime(2026, 1, 2),
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 2),
      );

      when(() => cubit.state).thenReturn(
        buildLoadedState(
          selectedSchedule: publishedSchedule,
          rows: [availability],
        ),
      );

      await tester.pumpWidget(buildTestWidget());

      final messageFinder = find.text(t.publishedScheduleCannotSaveDraft);

      await tester.scrollUntilVisible(
        messageFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(messageFinder, findsOneWidget);
    });
  });
}
