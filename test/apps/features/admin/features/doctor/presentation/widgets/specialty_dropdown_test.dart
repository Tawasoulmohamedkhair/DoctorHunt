
import 'package:doctor_hunt/apps/core/helper/specialty_localization.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/specialty_dropdown.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<SpecialtyModel> specialties;
  late String? selectedSpecialtyId;
  late List<String?> changedValues;

  Widget buildTestWidget({
    required List<SpecialtyModel> specialties,
    String? selectedSpecialtyId,
    ValueChanged<String?>? onChanged,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Scaffold(
          body: SpecialtyDropdown(
            specialties: specialties,
            selectedSpecialtyId: selectedSpecialtyId,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    );
  }

  setUp(() {
    specialties = [
      const SpecialtyModel(
        id: 'cardiology',
        name: 'Cardiology',
      ),
      const SpecialtyModel(
        id: 'dermatology',
        name: 'Dermatology',
      ),
    ];

    selectedSpecialtyId = null;
    changedValues = [];
  });

  group('SpecialtyDropdown', () {
    testWidgets('displays select specialty hint when no specialty is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
          selectedSpecialtyId: selectedSpecialtyId,
        ),
      );

      final context = tester.element(find.byType(SpecialtyDropdown));
      final t = Translations.of(context);

      expect(find.text(t.selectSpecialty), findsOneWidget);
    });

    testWidgets('displays all available specialties in dropdown', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
        ),
      );

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(SpecialtyDropdown));

      for (final specialty in specialties) {
        final localizedName = localizeSpecialty(
          context,
          specialty.name,
        );

        expect(find.text(localizedName), findsWidgets);
      }
    });

    testWidgets('displays selected specialty', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
          selectedSpecialtyId: 'cardiology',
        ),
      );

      final context = tester.element(find.byType(SpecialtyDropdown));
      final localizedName = localizeSpecialty(
        context,
        'Cardiology',
      );

      expect(find.text(localizedName), findsOneWidget);
    });

    testWidgets('calls onChanged with selected specialty ID', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
          onChanged: changedValues.add,
        ),
      );

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(SpecialtyDropdown));
      final localizedName = localizeSpecialty(
        context,
        'Dermatology',
      );

      await tester.tap(find.text(localizedName).last);
      await tester.pumpAndSettle();

      expect(changedValues, ['dermatology']);
    });

    testWidgets('uses hint when selected specialty ID does not exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
          selectedSpecialtyId: 'unknown-specialty',
        ),
      );

      final context = tester.element(find.byType(SpecialtyDropdown));
      final t = Translations.of(context);

      expect(find.text(t.selectSpecialty), findsOneWidget);
    });

    testWidgets('supports empty specialties list', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: [],
        ),
      );

      final context = tester.element(find.byType(SpecialtyDropdown));
      final t = Translations.of(context);

      expect(find.byType(DropdownButton<String>), findsOneWidget);
      expect(find.text(t.selectSpecialty), findsOneWidget);
    });

    testWidgets('does not display selected value when specialties are empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: [],
          selectedSpecialtyId: 'cardiology',
        ),
      );

      final context = tester.element(find.byType(SpecialtyDropdown));
      final t = Translations.of(context);

      expect(find.text(t.selectSpecialty), findsOneWidget);
    });

    testWidgets('uses expanded dropdown layout', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
        ),
      );

      final dropdown = tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>),
      );

      expect(dropdown.isExpanded, isTrue);
    });

    testWidgets('displays dropdown arrow icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          specialties: specialties,
        ),
      );

      expect(
        find.byIcon(Icons.keyboard_arrow_down_rounded),
        findsOneWidget,
      );
    });
  });
}
