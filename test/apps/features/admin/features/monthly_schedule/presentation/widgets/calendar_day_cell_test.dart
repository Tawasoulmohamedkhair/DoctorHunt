import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/calendar_day_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDayCell', () {
    AvailabilityModel createAvailability({
      String id = 'availability-1',
      String doctorId = 'doctor-1',
    }) {
      return AvailabilityModel(
        id: id,
        scheduleId: 'schedule-1',
        doctorId: doctorId,
        medicalServiceId: 'service-1',
        workDate: DateTime(2026, 11, 10),
        shift: 'morning',
        startTime: '09:00:00',
        endTime: '12:00:00',
        slotDurationMinutes: 30,
      );
    }

    MonthlyDoctorSchedule createDoctor({
      String doctorId = 'doctor-1',
      String status = 'published',
    }) {
      return MonthlyDoctorSchedule(
        doctorId: doctorId,
        doctorName: 'Doctor One',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: status,
        scheduleVersion: 1,
        availability: [],
      );
    }

    MonthlyCalendarDayEntry createEntry({
      String doctorId = 'doctor-1',
      String status = 'published',
      String availabilityId = 'availability-1',
    }) {
      return MonthlyCalendarDayEntry(
        doctor: createDoctor(doctorId: doctorId, status: status),
        availability: createAvailability(
          id: availabilityId,
          doctorId: doctorId,
        ),
      );
    }

    MonthlyCalendarDay createDay({
      int day = 10,
      List<MonthlyCalendarDayEntry> entries = const [],
    }) {
      return MonthlyCalendarDay(
        date: DateTime(2026, 11, day),
        entries: entries,
      );
    }

    Widget createWidget({
      required MonthlyCalendarDay day,
      VoidCallback? onTap,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 70,
              height: 70,
              child: CalendarDayCell(day: day, onTap: onTap ?? () {}),
            ),
          ),
        ),
      );
    }

    Finder statusDot(Color color) {
      return find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == color,
      );
    }

    testWidgets('displays the correct day number', (tester) async {
      await tester.pumpWidget(createWidget(day: createDay(day: 15)));

      expect(find.text('15'), findsOneWidget);
    });

    testWidgets(
      'does not display count or status dots when there is no schedule',
      (tester) async {
        await tester.pumpWidget(createWidget(day: createDay()));

        expect(find.text('10'), findsOneWidget);
        expect(statusDot(AppColors.primaryDark), findsNothing);
        expect(statusDot(AppColors.yellow), findsNothing);
      },
    );

    testWidgets('displays published status indicator', (tester) async {
      await tester.pumpWidget(
        createWidget(
          day: createDay(entries: [createEntry(status: 'published')]),
        ),
      );

      expect(statusDot(AppColors.primaryDark), findsOneWidget);
      expect(statusDot(AppColors.yellow), findsNothing);
    });

    testWidgets('displays draft status indicator', (tester) async {
      await tester.pumpWidget(
        createWidget(
          day: createDay(entries: [createEntry(status: 'draft')]),
        ),
      );

      expect(statusDot(AppColors.primaryDark), findsNothing);
      expect(statusDot(AppColors.yellow), findsOneWidget);
    });

    testWidgets('displays both indicators when published and draft exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(
          day: createDay(
            entries: [
              createEntry(doctorId: 'doctor-1', status: 'published'),
              createEntry(
                doctorId: 'doctor-2',
                status: 'draft',
                availabilityId: 'availability-2',
              ),
            ],
          ),
        ),
      );

      expect(statusDot(AppColors.primaryDark), findsOneWidget);
      expect(statusDot(AppColors.yellow), findsOneWidget);
    });

    testWidgets('displays the number of schedule entries', (tester) async {
      await tester.pumpWidget(
        createWidget(
          day: createDay(
            entries: [
              createEntry(doctorId: 'doctor-1', status: 'published'),
              createEntry(
                doctorId: 'doctor-2',
                status: 'draft',
                availabilityId: 'availability-2',
              ),
            ],
          ),
        ),
      );

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('calls onTap when the cell is tapped', (tester) async {
      var wasTapped = false;

      await tester.pumpWidget(
        createWidget(day: createDay(), onTap: () => wasTapped = true),
      );

      await tester.tap(find.byType(CalendarDayCell));
      await tester.pump();

      expect(wasTapped, isTrue);
    });
  });
}
