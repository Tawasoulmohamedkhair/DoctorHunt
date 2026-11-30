import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/add_working_day_dialog.dart';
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
    DateTime? date,
    List<DoctorServiceModel>? testServices,
    List<ClinicOperatingHoursModel>? testShifts,
    ValueChanged<Map<String, dynamic>?>? onResult,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final result = await showDialog<Map<String, dynamic>>(
                  context: context,
                  builder: (_) => AddWorkingDayDialog(
                    date: date ?? testDate,
                    services: testServices ?? services,
                    availableShifts: testShifts ?? availableShifts,
                    weekdayName: weekdayName,
                    shiftLabel: shiftLabel,
                    formatTime: formatTime,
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

  group('AddWorkingDayDialog', () {
    testWidgets('displays dialog title with selected date', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      final expectedTitle = t.addScheduleDay
          .replaceAll('{weekday}', 'Monday')
          .replaceAll('{day}', '5');

      expect(find.text(expectedTitle), findsOneWidget);
    });

    testWidgets('displays medical services dropdown', (tester) async {
      await openDialog(tester);

      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays available shifts dropdown', (tester) async {
      await openDialog(tester);

      expect(find.textContaining('Morning'), findsOneWidget);
      expect(find.textContaining('08:00'), findsOneWidget);
    });

    testWidgets('displays default clinic hours information', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      expect(find.text(t.defaultClinicHoursForShift), findsOneWidget);
    });

    testWidgets('displays cancel and add buttons', (tester) async {
      await openDialog(tester);

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      expect(find.text(t.cancel), findsOneWidget);
      expect(find.text(t.add), findsOneWidget);
    });

    testWidgets('returns default selected service and shift when added', (
      tester,
    ) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      await tester.tap(find.text(t.add));
      await tester.pumpAndSettle();

      expect(result, {
        'medical_service_id': 'service-1',
        'shift': 'morning',
        'start_time': '08:00',
        'end_time': '14:00',
        'slot_duration_minutes': 30,
      });
    });

    testWidgets('returns selected service when changed', (tester) async {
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

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      await tester.tap(find.text(t.add));
      await tester.pumpAndSettle();

      expect(result?['medical_service_id'], 'service-2');
    });

    testWidgets('returns selected shift and its hours when changed', (
      tester,
    ) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Morning'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Evening'));
      await tester.pumpAndSettle();

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      await tester.tap(find.text(t.add));
      await tester.pumpAndSettle();

      expect(result?['shift'], 'evening');
      expect(result?['start_time'], '16:00');
      expect(result?['end_time'], '22:00');
    });

    testWidgets('returns null when cancelled', (tester) async {
      Map<String, dynamic>? result = {'initial': true};

      await tester.pumpWidget(
        buildTestWidget(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      final t = Translations.of(
        tester.element(find.byType(AddWorkingDayDialog)),
      );

      await tester.tap(find.text(t.cancel));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });

    testWidgets('renders without exceptions', (tester) async {
      await openDialog(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
