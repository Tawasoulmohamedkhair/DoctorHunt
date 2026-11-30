import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/edit_published_availability_dialog.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final testDate = DateTime(2026, 10, 5);

  final services = [
    DoctorServiceModel(
      medicalServiceId: 'service-1',
      name: 'Cardiology',
      isActive: true,
    ),
    DoctorServiceModel(
      medicalServiceId: 'service-2',
      name: 'Neurology',
      isActive: true,
    ),
  ];

  final availableShifts = [
    ClinicOperatingHoursModel(
      dayOfWeek: 1,
      shift: 'morning',
      startTime: '08:00:00',
      endTime: '14:00:00',
      isOpen: true,
    ),
    ClinicOperatingHoursModel(
      dayOfWeek: 1,
      shift: 'evening',
      startTime: '16:00:00',
      endTime: '22:00:00',
      isOpen: true,
    ),
  ];

  String weekdayName(int weekday) => 'Monday';

  String shiftLabel(String shift) {
    switch (shift) {
      case 'morning':
        return 'Morning';
      case 'evening':
        return 'Evening';
      default:
        return shift;
    }
  }

  String formatTime(String time) {
    return time.split(':').take(2).join(':');
  }

  Widget buildTestWidget({
    String? initialServiceId,
    String? initialShift,
    String initialStartTime = '09:00',
    String initialEndTime = '12:00',
    ValueChanged<Map<String, dynamic>?>? onResult,
    ValueChanged<String>? onValidationError,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final result = await showDialog<Map<String, dynamic>>(
                  context: context,
                  builder: (_) => EditPublishedAvailabilityDialog(
                    date: testDate,
                    services: services,
                    availableShifts: availableShifts,
                    initialServiceId: initialServiceId ?? 'service-1',
                    initialShift: initialShift ?? 'morning',
                    initialStartTime: initialStartTime,
                    initialEndTime: initialEndTime,
                    weekdayName: weekdayName,
                    shiftLabel: shiftLabel,
                    formatTime: formatTime,
                    onValidationError: onValidationError ?? (_) {},
                  ),
                );

                onResult?.call(result);
              },
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
  }

  Future<void> saveDialog(WidgetTester tester) async {
    final t = Translations.of(
      tester.element(find.byType(EditPublishedAvailabilityDialog)),
    );

    await tester.tap(find.text(t.savechange));
    await tester.pumpAndSettle();
  }

  group('EditPublishedAvailabilityDialog', () {
    testWidgets('displays dialog title with selected date', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      final expectedTitle = t.editScheduleDay
          .replaceAll('{weekday}', 'Monday')
          .replaceAll('{day}', '5');

      expect(find.text(expectedTitle), findsOneWidget);
    });

    testWidgets('displays initial medical service', (tester) async {
      await openDialog(tester);

      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays initial shift', (tester) async {
      await openDialog(tester);

      expect(find.text('Morning'), findsOneWidget);
    });

    testWidgets('displays initial clinic hours', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(find.text('${t.clinicHours}: 08:00 – 14:00'), findsOneWidget);
    });

    testWidgets('displays initial start and end times', (tester) async {
      await openDialog(tester);

      final textFields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();

      expect(textFields, hasLength(2));
      expect(textFields[0].controller?.text, '09:00');
      expect(textFields[1].controller?.text, '12:00');
    });

    testWidgets('displays cancel and save buttons', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text(t.savechange), findsOneWidget);
    });

    testWidgets('changes selected medical service', (tester) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cardiology'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Neurology'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      expect(result?['medical_service_id'], 'service-2');
    });

    testWidgets('changes selected shift and clinic hours', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(find.text('${t.clinicHours}: 16:00 – 22:00'), findsOneWidget);
    });

    testWidgets('returns updated values when saved', (tester) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      expect(result, {
        'medical_service_id': 'service-1',
        'shift': 'morning',
        'start_time': '09:00',
        'end_time': '12:00',
      });
    });

    testWidgets('normalizes single digit hour when saved', (tester) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        buildTestWidget(
          initialStartTime: '9:00',
          initialEndTime: '12:00',
          onResult: (value) => result = value,
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      expect(result?['start_time'], '09:00');
    });

    testWidgets('shows validation error for invalid time format', (
      tester,
    ) async {
      String? validationError;

      await tester.pumpWidget(
        buildTestWidget(
          initialStartTime: '25:00',
          onValidationError: (message) => validationError = message,
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(validationError, t.invalidTimeRange);
      expect(find.byType(EditPublishedAvailabilityDialog), findsOneWidget);
    });

    testWidgets('shows validation error when end time is before start time', (
      tester,
    ) async {
      String? validationError;

      await tester.pumpWidget(
        buildTestWidget(
          initialStartTime: '12:00',
          initialEndTime: '09:00',
          onValidationError: (message) => validationError = message,
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(validationError, t.invalidTimeRange);
      expect(find.byType(EditPublishedAvailabilityDialog), findsOneWidget);
    });

    testWidgets('shows validation error when times exceed clinic hours', (
      tester,
    ) async {
      String? validationError;

      await tester.pumpWidget(
        buildTestWidget(
          initialStartTime: '07:00',
          initialEndTime: '12:00',
          onValidationError: (message) => validationError = message,
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await saveDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(EditPublishedAvailabilityDialog)),
      );

      expect(validationError, t.timesOutsideClinicHours);
      expect(find.byType(EditPublishedAvailabilityDialog), findsOneWidget);
    });

    testWidgets('returns null when cancelled', (tester) async {
      Map<String, dynamic>? result = {'initial': true};

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });

    testWidgets('renders without exceptions', (tester) async {
      await openDialog(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
