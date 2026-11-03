
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widget/doctor_details_info_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DoctorModel createDoctor({
    String specialtyName = 'Cardiology',
    double rating = 4.5,
    int reviewsCount = 20,
    double fee = 15.0,
  }) {
    return DoctorModel(
      id: 'doctor-1',
      fullName: 'Dr. Ahmed',
      specialtyId: 'specialty-1',
      specialtyName: specialtyName,
      rating: rating,
      reviewsCount: reviewsCount,
      fee: fee,
      isActive: true,
    );
  }

  Widget buildTestWidget({
    required DoctorModel doctor,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: DoctorDetailsInfoCard(
              doctor: doctor,
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorDetailsInfoCard', () {
    testWidgets('displays specialty label and localized specialty', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(),
        ),
      );

      

final t = Translations.of(
  tester.element(find.byType(DoctorDetailsInfoCard)),
);

expect(find.text(t.specialty), findsOneWidget);      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays rating and reviews count', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(
            rating: 4.5,
            reviewsCount: 20,
          ),
        ),
      );

      final context = tester.element(
        find.byType(DoctorDetailsInfoCard),
      );
      final t = Translations.of(context);

      expect(find.text(t.rating), findsOneWidget);
      expect(find.text('4.5 • 20 ${t.reviews}'), findsOneWidget);
    });

    testWidgets('displays consultation fee with two decimal places', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(fee: 15),
        ),
      );

      final context = tester.element(
        find.byType(DoctorDetailsInfoCard),
      );
      final t = Translations.of(context);

      expect(find.text(t.consultationFee), findsOneWidget);
      expect(find.text(r'$15.00'), findsOneWidget);
    });

    testWidgets('formats rating to one decimal place', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(
            rating: 4.567,
            reviewsCount: 8,
          ),
        ),
      );

      final context = tester.element(
        find.byType(DoctorDetailsInfoCard),
      );
      final t = Translations.of(context);

      expect(find.text('4.6 • 8 ${t.reviews}'), findsOneWidget);
    });

    testWidgets('formats consultation fee to two decimal places', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(fee: 12.5),
        ),
      );

      expect(find.text(r'$12.50'), findsOneWidget);
    });

    testWidgets('displays all expected icons', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(),
        ),
      );

      expect(
        find.byIcon(Icons.medical_services_outlined),
        findsOneWidget,
      );
      expect(
        find.byIcon(Icons.star_rounded),
        findsOneWidget,
      );
      expect(
        find.byIcon(Icons.payments_outlined),
        findsOneWidget,
      );
    });

    testWidgets('uses expected rating icon color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(),
        ),
      );

      final ratingIcon = tester.widget<Icon>(
        find.byIcon(Icons.star_rounded),
      );

      expect(ratingIcon.color, const Color(0xFFF6D060));
    });

    testWidgets('uses success color for specialty and fee icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(),
        ),
      );

      final specialtyIcon = tester.widget<Icon>(
        find.byIcon(Icons.medical_services_outlined),
      );

      final feeIcon = tester.widget<Icon>(
        find.byIcon(Icons.payments_outlined),
      );

      expect(specialtyIcon.color, AppColors.success);
      expect(feeIcon.color, AppColors.success);
    });

    testWidgets('displays three information rows and two dividers', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(),
        ),
      );

      expect(find.byType(Divider), findsNWidgets(2));
      expect(find.byType(Row), findsNWidgets(3));
    });

    testWidgets('renders correctly with zero rating, reviews and fee', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(
            rating: 0,
            reviewsCount: 0,
            fee: 0,
          ),
        ),
      );

      final context = tester.element(
        find.byType(DoctorDetailsInfoCard),
      );
      final t = Translations.of(context);

      expect(find.text('0.0 • 0 ${t.reviews}'), findsOneWidget);
      expect(find.text(r'$0.00'), findsOneWidget);
    });
  });
}
