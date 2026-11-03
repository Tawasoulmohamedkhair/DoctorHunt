import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_day_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final testDate = DateTime(2026, 10, 5); // Monday

  final workingHours = [
    const ClinicOperatingHoursModel(
      dayOfWeek: 1,
      shift: 'morning',
      startTime: '08:00',
      endTime: '14:00',
      isOpen: true,
    ),
  ];

  final services = [
    const DoctorServiceModel(
      medicalServiceId: 'service-1',
      name: 'Cardiology',
      isActive: true,
    ),
  ];

  final availabilityRow = {
    'work_date': '2026-10-05',
    'shift': 'morning',
    'start_time': '08:00:00',
    'end_time': '14:30:00',
    'medical_service_id': 'service-1',
  };

  Widget buildTestWidget({
    DateTime? date,
    ScheduleState? state,
    List<Map<String, dynamic>> sourceRows = const [],
    bool isPublished = false,
    bool isBusy = false,
    String weekdayLabel = 'Monday',
    VoidCallback? onAddWorkingDay,
    ValueChanged<Map<String, dynamic>>? onRemoveDraftDay,
    ValueChanged<Map<String, dynamic>>? onEditPublishedAvailability,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: ScheduleDayCard(
              date: date ?? testDate,
              state: state ?? const ScheduleState(),
              sourceRows: sourceRows,
              isPublished: isPublished,
              isBusy: isBusy,
              weekdayLabel: weekdayLabel,
              onAddWorkingDay: onAddWorkingDay ?? () {},
              onRemoveDraftDay: onRemoveDraftDay ?? (_) {},
              onEditPublishedAvailability:
                  onEditPublishedAvailability ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  ScheduleState buildOpenState() {
    return ScheduleState(operatingHours: workingHours, services: services);
  }

  group('ScheduleDayCard', () {
    testWidgets('displays day number and weekday label', (tester) async {
      await tester.pumpWidget(buildTestWidget(state: buildOpenState()));

      expect(find.text('5'), findsOneWidget);
      expect(find.text('Monday'), findsOneWidget);
    });

    testWidgets('displays closed label when clinic is closed', (tester) async {
      await tester.pumpWidget(buildTestWidget(state: const ScheduleState()));

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.text('Monday • ${t.closed}'), findsOneWidget);
      expect(find.text(t.clinicClosed), findsOneWidget);
    });

    testWidgets('displays add working day button when day is open and empty', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(state: buildOpenState()));

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.text(t.addWorkingDay), findsOneWidget);
    });

    testWidgets('calls onAddWorkingDay when add button is tapped', (
      tester,
    ) async {
      var called = false;

      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          onAddWorkingDay: () => called = true,
        ),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      await tester.tap(find.text(t.addWorkingDay));

      expect(called, isTrue);
    });

    testWidgets('does not display add button when clinic is closed', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(state: const ScheduleState()));

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.text(t.addWorkingDay), findsNothing);
    });

    testWidgets('displays availability details', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [availabilityRow]),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.text(t.morning), findsOneWidget);
      expect(find.text('08:00 – 14:30'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('formats availability time without seconds', (tester) async {
      final row = {
        ...availabilityRow,
        'start_time': '09:05:00',
        'end_time': '16:45:00',
      };

      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [row]),
      );

      expect(find.text('09:05 – 16:45'), findsOneWidget);
    });

    testWidgets('displays fallback service name when service is missing', (
      tester,
    ) async {
      final row = {...availabilityRow, 'medical_service_id': 'unknown-service'};

      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [row]),
      );

      expect(find.text('Medical service'), findsOneWidget);
    });

    testWidgets('displays edit button for published availability', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isPublished: true,
        ),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.byTooltip(t.editPublishedAvailability), findsOneWidget);
      expect(find.byTooltip(t.removeFromDraft), findsNothing);
    });

    testWidgets('calls onEditPublishedAvailability with correct row', (
      tester,
    ) async {
      Map<String, dynamic>? receivedRow;

      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isPublished: true,
          onEditPublishedAvailability: (row) => receivedRow = row,
        ),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      await tester.tap(find.byTooltip(t.editPublishedAvailability));

      expect(receivedRow, availabilityRow);
    });

    testWidgets('displays remove button for draft availability', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isPublished: false,
        ),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      expect(find.byTooltip(t.removeFromDraft), findsOneWidget);
      expect(find.byTooltip(t.editPublishedAvailability), findsNothing);
    });

    testWidgets('calls onRemoveDraftDay with correct row', (tester) async {
      Map<String, dynamic>? receivedRow;

      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          onRemoveDraftDay: (row) => receivedRow = row,
        ),
      );

      final t = Translations.of(tester.element(find.byType(ScheduleDayCard)));

      await tester.tap(find.byTooltip(t.removeFromDraft));

      expect(receivedRow, availabilityRow);
    });

    testWidgets('disables edit button when busy', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isPublished: true,
          isBusy: true,
        ),
      );

      final tooltip = Translations.of(
        tester.element(find.byType(ScheduleDayCard)),
      ).editPublishedAvailability;

      final editButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

      expect(editButton.onPressed, isNull);
    });

    testWidgets('disables edit button when busy', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isPublished: true,
          isBusy: true,
        ),
      );

      final tooltip = Translations.of(
        tester.element(find.byType(ScheduleDayCard)),
      ).editPublishedAvailability;

      final editButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

      expect(editButton.onPressed, isNull);
    });

    testWidgets('disables remove button when busy', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [availabilityRow],
          isBusy: true,
        ),
      );

      final tooltip = Translations.of(
        tester.element(find.byType(ScheduleDayCard)),
      ).removeFromDraft;

      final removeButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

      expect(removeButton.onPressed, isNull);
    });

    testWidgets('does not display availability for another date', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          state: buildOpenState(),
          sourceRows: [
            {...availabilityRow, 'work_date': '2026-10-06'},
          ],
        ),
      );

      expect(find.text('08:00 – 14:30'), findsNothing);
    });

    testWidgets('displays check icon when day has availability', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [availabilityRow]),
      );

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('uses morning icon for morning shift', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [availabilityRow]),
      );

      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
    });

    testWidgets('uses night icon for evening shift', (tester) async {
      final row = {...availabilityRow, 'shift': 'evening'};

      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [row]),
      );

      expect(find.byIcon(Icons.nights_stay), findsOneWidget);
    });

    testWidgets('displays Friday day number in red container', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          date: DateTime(2026, 10, 2),
          weekdayLabel: 'Friday',
          state: const ScheduleState(),
        ),
      );

      final dayContainer = tester.widget<Container>(
        find
            .ancestor(of: find.text('2'), matching: find.byType(Container))
            .first,
      );

      final decoration = dayContainer.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.surfaceRed);
    });

    testWidgets('renders without layout exceptions', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(state: buildOpenState(), sourceRows: [availabilityRow]),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
