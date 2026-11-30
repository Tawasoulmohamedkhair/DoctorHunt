import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/doctor_schedule_tile.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DoctorScheduleTile', () {
    late MonthlyCalendarDayEntry entry;

    MonthlyCalendarDayEntry createEntry({
      String? status = 'published',
      String startTime = '9:05:00',
      String endTime = '12:30:00',
    }) {
      final availability = AvailabilityModel(
        id: 'availability-1',
        scheduleId: 'schedule-1',
        doctorId: 'doctor-1',
        medicalServiceId: 'service-1',
        workDate: DateTime(2026, 11, 10),
        shift: 'morning',
        startTime: startTime,
        endTime: endTime,
        slotDurationMinutes: 30,
      );

      final doctor = MonthlyDoctorSchedule(
        doctorId: 'doctor-1',
        doctorName: 'Dr. Ahmed',
        isActive: true,
        scheduleId: 'schedule-1',
        scheduleStatus: status,
        scheduleVersion: 1,
        availability: [],
      );

      return MonthlyCalendarDayEntry(
        doctor: doctor,
        availability: availability,
      );
    }

    Widget createWidget({
      required MonthlyCalendarDayEntry entry,
      VoidCallback? onTap,
    }) {
      return TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: DoctorScheduleTile(entry: entry, onTap: onTap ?? () {}),
          ),
        ),
      );
    }

    testWidgets('displays doctor name', (tester) async {
      entry = createEntry();

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text('Dr. Ahmed'), findsOneWidget);
    });

    testWidgets('formats time with leading zero', (tester) async {
      entry = createEntry(startTime: '9:05:00', endTime: '12:30:00');

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text('09:05 - 12:30'), findsOneWidget);
    });

    testWidgets('keeps original value when time has no minutes part', (
      tester,
    ) async {
      entry = createEntry(startTime: '09', endTime: '12');

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text('09 - 12'), findsOneWidget);
    });

    testWidgets('displays published label', (tester) async {
      entry = createEntry(status: 'published');

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text(t.published), findsOneWidget);
    });

    testWidgets('displays draft label', (tester) async {
      entry = createEntry(status: 'draft');

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text(t.draft), findsOneWidget);
    });

    testWidgets('displays unknown status as provided', (tester) async {
      entry = createEntry(status: 'archived');

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text('archived'), findsOneWidget);
    });

    testWidgets('does not display status label when status is null', (
      tester,
    ) async {
      entry = createEntry(status: null);

      await tester.pumpWidget(createWidget(entry: entry));

      expect(find.text(t.published), findsNothing);
      expect(find.text(t.draft), findsNothing);
    });

    testWidgets('calls onTap when tile is tapped', (tester) async {
      entry = createEntry();
      var tapped = false;

      await tester.pumpWidget(
        createWidget(entry: entry, onTap: () => tapped = true),
      );

      await tester.tap(find.byType(DoctorScheduleTile));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
