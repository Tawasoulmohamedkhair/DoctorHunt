import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_calendar_grid.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_error_view.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_widget.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/schedule_legend.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final month = DateTime(2026, 11);

  MonthlyDoctorSchedule createDoctor({
    String doctorId = 'doctor-1',
    String doctorName = 'Ahmed',
  }) {
    return MonthlyDoctorSchedule(
      doctorId: doctorId,
      doctorName: doctorName,
      isActive: true,
      scheduleId: 'schedule-1',
      scheduleStatus: 'published',
      scheduleVersion: 1,
      availability: const [],
    );
  }

  Widget createWidget({
    List<MonthlyDoctorSchedule> doctors = const [],
    bool isLoading = false,
    bool hasError = false,
    VoidCallback? onPreviousMonth,
    VoidCallback? onNextMonth,
    Future<void> Function()? onRetry,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: MonthlyScheduleContent(
            month: month,
            doctors: doctors,
            isLoading: isLoading,
            hasError: hasError,
            errorCode: null,
            onPreviousMonth: onPreviousMonth ?? () {},
            onNextMonth: onNextMonth ?? () {},
            onRetry: onRetry ?? () async {},
          ),
        ),
      ),
    );
  }

  group('MonthlyScheduleContent', () {
    testWidgets(
      'displays error view when hasError is true and doctors are empty',
      (tester) async {
        await tester.pumpWidget(createWidget(hasError: true));

        expect(find.byType(MonthlyScheduleErrorView), findsOneWidget);

        expect(find.text(t.unableToLoadMonthlySchedule), findsOneWidget);

        expect(find.byType(MonthlyCalendarGrid), findsNothing);
      },
    );

    testWidgets(
      'displays loading indicator when loading and doctors are empty',
      (tester) async {
        await tester.pumpWidget(createWidget(isLoading: true));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        expect(find.byType(MonthlyCalendarGrid), findsNothing);
      },
    );

    testWidgets('displays calendar content when doctors are available', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(doctors: [createDoctor()]));

      expect(find.byType(MonthlyCalendarGrid), findsOneWidget);
      expect(find.byType(ScheduleLegend), findsOneWidget);
      expect(find.text('Ahmed'), findsNothing);
    });

    testWidgets(
      'displays linear progress indicator while refreshing existing data',
      (tester) async {
        await tester.pumpWidget(
          createWidget(doctors: [createDoctor()], isLoading: true),
        );

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byType(MonthlyCalendarGrid), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'displays error banner while keeping existing calendar content',
      (tester) async {
        await tester.pumpWidget(
          createWidget(doctors: [createDoctor()], hasError: true),
        );

        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

        expect(find.text(t.unableToLoadMonthlySchedule), findsOneWidget);

        expect(find.byType(MonthlyCalendarGrid), findsOneWidget);
        expect(find.byType(ScheduleLegend), findsOneWidget);
      },
    );

    testWidgets('calls onPreviousMonth when previous month button is tapped', (
      tester,
    ) async {
      var called = false;

      await tester.pumpWidget(
        createWidget(onPreviousMonth: () => called = true),
      );

      final buttons = find.byType(IconButton);

      await tester.tap(buttons.first);
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('calls onNextMonth when next month button is tapped', (
      tester,
    ) async {
      var called = false;

      await tester.pumpWidget(createWidget(onNextMonth: () => called = true));

      final buttons = find.byType(IconButton);

      await tester.tap(buttons.last);
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('disables month navigation while loading existing data', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(doctors: [createDoctor()], isLoading: true),
      );

      final buttons = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .toList();

      expect(buttons, hasLength(2));

      for (final button in buttons) {
        expect(button.onPressed, isNull);
      }
    });
  });
}
