import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_content.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_calendar.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_day_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_draft_actions.dart';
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
    List<Map<String, dynamic>> sourceRows = const [],
    bool isBusy = false,
    bool isPublished = false,
    bool isSaving = false,
    bool isPublishing = false,
    bool canPublish = true,
    bool hasUnsavedChanges = false,
    ValueChanged<DateTime>? onDaySelected,
    VoidCallback? onAddWorkingDay,
    ValueChanged<Map<String, dynamic>>? onRemoveDraftDay,
    ValueChanged<Map<String, dynamic>>? onEditPublishedAvailability,
    VoidCallback? onSave,
    VoidCallback? onPublish,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: ScheduleContent(
              selectedMonth: month ?? selectedMonth,
              selectedDate: date ?? selectedDate,
              monthLabel: monthLabel,
              weekdayLabel: weekdayLabel,
              state: state ?? const ScheduleState(),
              sourceRows: sourceRows,
              isBusy: isBusy,
              isPublished: isPublished,
              isSaving: isSaving,
              isPublishing: isPublishing,
              canPublish: canPublish,
              hasUnsavedChanges: hasUnsavedChanges,
              onDaySelected: onDaySelected ?? (_) {},
              onAddWorkingDay: onAddWorkingDay ?? () {},
              onRemoveDraftDay: onRemoveDraftDay ?? (_) {},
              onEditPublishedAvailability:
                  onEditPublishedAvailability ?? (_) {},
              onSave: onSave ?? () {},
              onPublish: onPublish ?? () {},
            ),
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

      await tester.scrollUntilVisible(
        find.byType(ScheduleDraftActions),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.byType(ScheduleDraftActions), findsOneWidget);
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

    testWidgets('displays draft actions when schedule is not published', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isPublished: false));

      await tester.scrollUntilVisible(
        find.byType(ScheduleDraftActions),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.byType(ScheduleDraftActions), findsOneWidget);
    });

    testWidgets('hides draft actions when schedule is published', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isPublished: true));

      expect(find.byType(ScheduleDraftActions), findsNothing);
    });

    testWidgets('displays published schedule message', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: true));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      final message = find.text(t.publishedScheduleCannotSaveDraft);

      await tester.scrollUntilVisible(
        message,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(message, findsOneWidget);
    });

    testWidgets('hides published schedule message for draft', (tester) async {
      await tester.pumpWidget(buildTestWidget(isPublished: false));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      expect(find.text(t.publishedScheduleCannotSaveDraft), findsNothing);
    });

    testWidgets('calls onSave when save button is tapped', (tester) async {
      var saveCalled = false;

      await tester.pumpWidget(buildTestWidget(onSave: () => saveCalled = true));

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      final saveButton = find.text(t.saveDraft);

      await tester.scrollUntilVisible(
        saveButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(saveButton);

      expect(saveCalled, isTrue);
    });

    testWidgets('calls onPublish when publish button is tapped', (
      tester,
    ) async {
      var publishCalled = false;

      await tester.pumpWidget(
        buildTestWidget(onPublish: () => publishCalled = true),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleContent)));

      final publishButton = find.text(t.publish);

      await tester.scrollUntilVisible(
        publishButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(publishButton);

      expect(publishCalled, isTrue);
    });

    testWidgets('does not display draft actions while published', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: true, isSaving: true, isPublishing: true),
      );

      expect(find.byType(ScheduleDraftActions), findsNothing);
    });

    testWidgets('renders without layout exceptions', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(tester.takeException(), isNull);
    });
  });
}
