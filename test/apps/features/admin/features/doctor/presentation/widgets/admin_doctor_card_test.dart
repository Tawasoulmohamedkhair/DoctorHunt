import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/admin_doctor_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_status_badge.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DoctorModel doctor;

  setUp(() {
    doctor = const DoctorModel(
      id: 'doctor-1',
      fullName: 'Mohamed Ahmed',
      specialtyId: 'specialty-1',
      specialtyName: 'Cardiology',
      imageUrl: null,
      rating: 4.5,
      reviewsCount: 10,
      fee: 25,
      isActive: true,
    );
  });

  Widget createWidget({required DoctorModel doctor, VoidCallback? onTap}) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: AdminDoctorCard(doctor: doctor, onTap: onTap),
        ),
      ),
    );
  }

  group('AdminDoctorCard', () {
    testWidgets('displays the doctor full name', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.text('Mohamed Ahmed'), findsOneWidget);
    });

    testWidgets('displays the doctor rating with one decimal place', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.text('4.5'), findsOneWidget);
    });

    testWidgets('displays the number of reviews', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.text('(10)'), findsOneWidget);
    });

    testWidgets('displays the doctor status badge', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.byType(DoctorStatusBadge), findsOneWidget);
    });

    testWidgets('passes the doctor active status to the badge', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      final badge = tester.widget<DoctorStatusBadge>(
        find.byType(DoctorStatusBadge),
      );

      expect(badge.isActive, isTrue);
      expect(badge.compact, isTrue);
    });

    testWidgets('uses AppImage to display the doctor image', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.byType(AppImage), findsOneWidget);
    });

    testWidgets('calls onTap when the card is tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        createWidget(doctor: doctor, onTap: () => tapped = true),
      );

      await tester.tap(find.byType(AdminDoctorCard));
      expect(tapped, isTrue);
    });

    testWidgets('does not require an onTap callback', (tester) async {
      await tester.pumpWidget(createWidget(doctor: doctor));

      expect(find.byType(AdminDoctorCard), findsOneWidget);

      await tester.tap(find.byType(AdminDoctorCard));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('truncates long doctor names to one line', (tester) async {
      final longNameDoctor = doctor.copyWith(
        fullName: 'Mohamed Ahmed Ibrahim Abdulrahman Al-Harthy',
      );

      await tester.pumpWidget(createWidget(doctor: longNameDoctor));

      final nameFinder = find.text(longNameDoctor.fullName);

      expect(nameFinder, findsOneWidget);

      final nameText = tester.widget<Text>(nameFinder);

      expect(nameText.maxLines, 1);
      expect(nameText.overflow, TextOverflow.ellipsis);
    });
  });
}

DoctorModel thisDoctor() {
  return const DoctorModel(
    id: 'doctor-1',
    fullName: 'Mohamed Ahmed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    imageUrl: null,
    rating: 4.5,
    reviewsCount: 10,
    fee: 25,
    isActive: true,
  );
}
