import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_day_details.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  MonthlyCalendarDay createEmptyDay() {
    return MonthlyCalendarDay(date: DateTime(2026, 11, 15), entries: const []);
  }

  MonthlyCalendarDay createDayWithEntries() {
    final doctor = MonthlyDoctorSchedule(
      doctorId: 'doctor-1',
      doctorName: 'Ahmed',
      isActive: true,
      scheduleId: 'schedule-1',
      scheduleStatus: 'published',
      scheduleVersion: 1,
      availability: const [],
    );

    final availability = AvailabilityModel(
      id: 'availability-1',
      scheduleId: 'schedule-1',
      doctorId: 'doctor-1',
      medicalServiceId: 'service-1',
      workDate: DateTime(2026, 11, 15),
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '13:00:00',
      slotDurationMinutes: 30,
    );

    return MonthlyCalendarDay(
      date: DateTime(2026, 11, 15),
      entries: [
        MonthlyCalendarDayEntry(doctor: doctor, availability: availability),
      ],
    );
  }

  Widget createWidget({
    required MonthlyCalendarDay day,
    ValueChanged<String>? onDoctorTap,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: MonthlyScheduleDayDetailsSheet(
            day: day,
            onDoctorTap: onDoctorTap ?? (_) {},
          ),
        ),
      ),
    );
  }

  group('MonthlyScheduleDayDetailsSheet', () {
    testWidgets('displays the selected date', (tester) async {
      final day = createEmptyDay();

      await tester.pumpWidget(createWidget(day: day));

      final expectedDate = DateFormat(
        'EEEE, d MMMM yyyy',
        'en',
      ).format(day.date);

      expect(find.text(expectedDate), findsOneWidget);
    });

    testWidgets('displays no-schedule message when day has no entries', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(day: createEmptyDay()));

      expect(find.text(t.noScheduleForThisDay), findsOneWidget);
    });

    testWidgets('displays doctor tile when day has schedule entries', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(day: createDayWithEntries()));

      expect(find.text('Ahmed'), findsOneWidget);
    });

    testWidgets('calls onDoctorTap with the selected doctor id', (
      tester,
    ) async {
      String? selectedDoctorId;

      await tester.pumpWidget(
        createWidget(
          day: createDayWithEntries(),
          onDoctorTap: (doctorId) {
            selectedDoctorId = doctorId;
          },
        ),
      );

      await tester.tap(find.text('Ahmed'));
      await tester.pump();

      expect(selectedDoctorId, 'doctor-1');
    });

    testWidgets('displays a DoctorScheduleTile for each entry', (tester) async {
      final day = createDayWithEntries();

      await tester.pumpWidget(createWidget(day: day));

      expect(find.text('Ahmed'), findsOneWidget);
    });
  });
}
