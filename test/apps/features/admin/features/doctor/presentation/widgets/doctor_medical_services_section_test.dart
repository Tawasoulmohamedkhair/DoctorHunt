
import 'package:doctor_hunt/apps/features/admin/features/doctor/data/models/medical_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_medical_services_section.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service1 = MedicalServiceModel(
    id: 'service-1',
    specialtyId: 'specialty-1',
    name: 'General Cardiology',
    isActive: true,
  );

  const service2 = MedicalServiceModel(
    id: 'service-2',
    specialtyId: 'specialty-1',
    name: 'Heart Failure',
    isActive: true,
  );

  Widget createWidget({
    List<MedicalServiceModel> services = const [],
    List<String> selectedServiceIds = const [],
    bool isLoading = false,
    bool hasSelectedSpecialty = true,
    bool enabled = true,
    ValueChanged<String>? onServiceChanged,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DoctorMedicalServicesSection(
              services: services,
              selectedServiceIds: selectedServiceIds,
              isLoading: isLoading,
              hasSelectedSpecialty: hasSelectedSpecialty,
              enabled: enabled,
              onServiceChanged: onServiceChanged ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorMedicalServicesSection', () {
    testWidgets('displays medical service title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text(t.medicalService), findsOneWidget);
    });

    testWidgets('displays loading indicator while loading', (tester) async {
      await tester.pumpWidget(createWidget(isLoading: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(t.pleaseSelectSpecialtyFirst), findsNothing);
    });

    testWidgets('asks user to select specialty when none is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(hasSelectedSpecialty: false),
      );

      expect(find.text(t.pleaseSelectSpecialtyFirst), findsOneWidget);
    });

    testWidgets('displays empty state when no services are available', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(
        find.text(t.noMedicalServicesAvailableForSpecialty),
        findsOneWidget,
      );
    });

    testWidgets('displays available medical services', (tester) async {
      await tester.pumpWidget(
        createWidget(services: const [service1, service2]),
      );

      expect(find.text(service1.name), findsOneWidget);
      expect(find.text(service2.name), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
    });

    testWidgets('reflects selected medical services', (tester) async {
      await tester.pumpWidget(
        createWidget(
          services: const [service1, service2],
          selectedServiceIds: const ['service-1'],
        ),
      );

      final firstCheckbox = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, service1.name),
      );

      final secondCheckbox = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, service2.name),
      );

      expect(firstCheckbox.value, isTrue);
      expect(secondCheckbox.value, isFalse);
    });

    testWidgets('calls callback when an available service is selected', (
      tester,
    ) async {
      String? selectedServiceId;

      await tester.pumpWidget(
        createWidget(
          services: const [service1],
          onServiceChanged: (id) => selectedServiceId = id,
        ),
      );

      await tester.tap(
        find.widgetWithText(CheckboxListTile, service1.name),
      );

      expect(selectedServiceId, service1.id);
    });

    testWidgets('disables service selection when widget is disabled', (
      tester,
    ) async {
      String? selectedServiceId;

      await tester.pumpWidget(
        createWidget(
          services: const [service1],
          enabled: false,
          onServiceChanged: (id) => selectedServiceId = id,
        ),
      );

      final checkbox = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, service1.name),
      );

      expect(checkbox.onChanged, isNull);

      await tester.tap(
        find.widgetWithText(CheckboxListTile, service1.name),
      );

      expect(selectedServiceId, isNull);
    });

    testWidgets('does not display services while loading', (tester) async {
      await tester.pumpWidget(
        createWidget(
          services: const [service1],
          isLoading: true,
        ),
      );

      expect(find.text(service1.name), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
