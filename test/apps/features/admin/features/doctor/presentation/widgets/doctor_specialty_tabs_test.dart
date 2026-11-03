
import 'package:doctor_hunt/apps/core/helper/specialty_localization.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widget/doctor_specialty_tabs.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<DoctorModel> doctors;
  late List<SpecialtyModel> specialties;
  late List<String?> selectedIds;

  DoctorModel createDoctor({
    required String id,
    required String specialtyId,
    required String specialtyName,
  }) {
    return DoctorModel(
      id: id,
      fullName: 'Dr. $id',
      specialtyId: specialtyId,
      specialtyName: specialtyName,
      rating: 4.5,
      reviewsCount: 10,
      fee: 20,
      isActive: true,
    );
  }

  Widget buildTestWidget({
    required List<DoctorModel> doctors,
    required List<SpecialtyModel> specialties,
    String? selectedSpecialtyId,
    ValueChanged<String?>? onSelected,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Scaffold(
          body: DoctorSpecialtyTabs(
            doctors: doctors,
            specialties: specialties,
            selectedSpecialtyId: selectedSpecialtyId,
            onSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    );
  }

  setUp(() {
    doctors = [
      createDoctor(
        id: '1',
        specialtyId: 'cardiology',
        specialtyName: 'Cardiology',
      ),
      createDoctor(
        id: '2',
        specialtyId: 'cardiology',
        specialtyName: 'Cardiology',
      ),
      createDoctor(
        id: '3',
        specialtyId: 'dermatology',
        specialtyName: 'Dermatology',
      ),
    ];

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

    selectedIds = [];
  });

  group('DoctorSpecialtyTabs', () {
    testWidgets('displays All tab with total doctors count', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
        ),
      );

      expect(find.text('All (3)'), findsOneWidget);
    });

    testWidgets('displays all specialties with their doctor counts', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
        ),
      );

      final context = tester.element(
        find.byType(DoctorSpecialtyTabs),
      );

      for (final specialty in specialties) {
        final count = doctors
            .where(
              (doctor) => doctor.specialtyId == specialty.id,
            )
            .length;

        final localizedName = localizeSpecialty(
          context,
          specialty.name,
        );

        expect(
          find.text('$localizedName ($count)'),
          findsOneWidget,
        );
      }
    });

    testWidgets('displays zero count for specialty without doctors', (
      tester,
    ) async {
      final specialtiesWithEmpty = [
        ...specialties,
        const SpecialtyModel(
          id: 'neurology',
          name: 'Neurology',
        ),
      ];

      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialtiesWithEmpty,
        ),
      );

      final context = tester.element(
        find.byType(DoctorSpecialtyTabs),
      );

      final localizedName = localizeSpecialty(
        context,
        'Neurology',
      );

      expect(
        find.text('$localizedName (0)'),
        findsOneWidget,
      );
    });

    testWidgets('calls onSelected with null when All tab is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
          selectedSpecialtyId: 'cardiology',
          onSelected: selectedIds.add,
        ),
      );

      await tester.tap(find.text('All (3)'));
      await tester.pump();

      expect(selectedIds, [null]);
    });

    testWidgets('calls onSelected with specialty ID when tab is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
          onSelected: selectedIds.add,
        ),
      );

      final context = tester.element(
        find.byType(DoctorSpecialtyTabs),
      );

      final localizedName = localizeSpecialty(
        context,
        'Cardiology',
      );

      await tester.tap(find.text('$localizedName (2)'));
      await tester.pump();

      expect(selectedIds, ['cardiology']);
    });

    testWidgets('displays All tab when selectedSpecialtyId is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
          selectedSpecialtyId: null,
        ),
      );

      final allText = tester.widget<Text>(
        find.text('All (3)'),
      );

      expect(allText.style?.color, isNotNull);
    });

    testWidgets('supports empty doctors list', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: [],
          specialties: specialties,
        ),
      );

      expect(find.text('All (0)'), findsOneWidget);

      final context = tester.element(
        find.byType(DoctorSpecialtyTabs),
      );

      for (final specialty in specialties) {
        final localizedName = localizeSpecialty(
          context,
          specialty.name,
        );

        expect(
          find.text('$localizedName (0)'),
          findsOneWidget,
        );
      }
    });

    testWidgets('supports empty specialties list', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: [],
        ),
      );

      expect(find.text('All (3)'), findsOneWidget);
      expect(find.byType(DoctorSpecialtyTabs), findsOneWidget);
    });

    testWidgets('supports empty doctors and specialties lists', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: [],
          specialties: [],
        ),
      );

      expect(find.text('All (0)'), findsOneWidget);
    });

    testWidgets('renders tabs inside a horizontal scroll view', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctors: doctors,
          specialties: specialties,
        ),
      );

      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(DoctorSpecialtyTabs),
          matching: find.byType(SingleChildScrollView),
        ),
      );

      expect(
        scrollView.scrollDirection,
        Axis.horizontal,
      );
    });
  });
}
