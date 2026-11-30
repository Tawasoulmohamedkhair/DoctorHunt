import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_calendar.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_content.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_day_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_info_banner.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final selectedDate = DateTime(2026, 10, 5);
  final selectedMonth = DateTime(2026, 10);

  Widget buildTestWidget({
    DateTime? date,
    DateTime? month,
    String monthLabel = 'October',
    String weekdayLabel = 'Monday',
    ScheduleState? state,
    List<ScheduleAvailabilityModel> sourceRows = const [],
    bool isBusy = false,
    bool isPublished = false,
    ValueChanged<DateTime>? onDaySelected,
    VoidCallback? onAddWorkingDay,
    ValueChanged<ScheduleAvailabilityModel>? onRemoveDraftDay,
    ValueChanged<ScheduleAvailabilityModel>? onEditPublishedAvailability,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: ScheduleContent(
            selectedMonth: month ?? selectedMonth,
            selectedDate: date ?? selectedDate,
            monthLabel: monthLabel,
            weekdayLabel: weekdayLabel,
            state: state ?? const ScheduleState(),
            sourceRows: sourceRows,
            isBusy: isBusy,
            isPublished: isPublished,
            onDaySelected: onDaySelected ?? (_) {},
            onAddWorkingDay: onAddWorkingDay ?? () {},
            onRemoveDraftDay: onRemoveDraftDay ?? (_) {},
            onEditPublishedAvailability: onEditPublishedAvailability ?? (_) {},
            onDeletePublishedAvailability: (value) {},
          ),
        ),
      ),
    );
  }

  group('ScheduleContent', () {
    testWidgets('displays all main schedule sections', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(ScheduleInfoBanner), findsOneWidget);
      expect(find.byType(ScheduleCalendar), findsOneWidget);
      expect(find.byType(ScheduleDayCard), findsOneWidget);
    });

    testWidgets('displays draft information banner', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: false));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      expect(find.text(t.addWorkingDaysDraft), findsOneWidget);
    });

    testWidgets('displays published information banner', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: true));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      expect(find.text(t.publishedScheduleProtected), findsOneWidget);
    });

    testWidgets('displays selected date header', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(weekdayLabel: 'Monday', monthLabel: 'October'),
      );

      expect(find.text('Monday, 5 October'), findsOneWidget);
    });

    testWidgets('passes selected date to ScheduleDayCard', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final dayCard = tester.widget<ScheduleDayCard>(
        find.byType(ScheduleDayCard),
      );

      expect(dayCard.date, selectedDate);
    });

    testWidgets('passes selected month to ScheduleCalendar', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final calendar = tester.widget<ScheduleCalendar>(
        find.byType(ScheduleCalendar),
      );

      expect(calendar.selectedMonth, selectedMonth);
    });

    testWidgets('passes selected date to ScheduleCalendar', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final calendar = tester.widget<ScheduleCalendar>(
        find.byType(ScheduleCalendar),
      );

      expect(calendar.selectedDate, selectedDate);
    });

    testWidgets('passes busy state to calendar and day card', (tester) async {
      await tester.pumpWidget(buildTestWidget(isBusy: true));

      final calendar = tester.widget<ScheduleCalendar>(
        find.byType(ScheduleCalendar),
      );

      final dayCard = tester.widget<ScheduleDayCard>(
        find.byType(ScheduleDayCard),
      );

      expect(calendar.isBusy, isTrue);
      expect(dayCard.isBusy, isTrue);
    });

    testWidgets('passes schedule state to calendar and day card', (
      tester,
    ) async {
      const state = ScheduleState(hasUnsavedChanges: true);

      await tester.pumpWidget(buildTestWidget(state: state));

      final calendar = tester.widget<ScheduleCalendar>(
        find.byType(ScheduleCalendar),
      );

      final dayCard = tester.widget<ScheduleDayCard>(
        find.byType(ScheduleDayCard),
      );

      expect(calendar.state, state);
      expect(dayCard.state, state);
    });

    testWidgets('passes published status to day card', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: true));

      final dayCard = tester.widget<ScheduleDayCard>(
        find.byType(ScheduleDayCard),
      );

      expect(dayCard.isPublished, isTrue);
    });

    testWidgets('displays published schedule message', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: true));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      final messageFinder = find.text(t.publishedScheduleCannotSaveDraft);

      await tester.scrollUntilVisible(
        messageFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(messageFinder, findsOneWidget);
    });

    testWidgets('hides published schedule message for draft', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: false));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      expect(find.text(t.publishedScheduleCannotSaveDraft), findsNothing);
    });

    testWidgets('renders without layout exceptions', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(tester.takeException(), isNull);
    });
  });
}
