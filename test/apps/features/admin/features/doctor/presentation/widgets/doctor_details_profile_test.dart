
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_status_badge.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_details_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DoctorModel createDoctor({
    String fullName = 'Dr. Ahmed Mohamed',
    String? imageUrl,
    bool isActive = true,
  }) {
    return DoctorModel(
      id: 'doctor-1',
      fullName: fullName,
      specialtyId: 'specialty-1',
      specialtyName: 'Cardiology',
      imageUrl: imageUrl,
      rating: 4.5,
      reviewsCount: 20,
      fee: 15.0,
      isActive: isActive,
    );
  }

  Widget buildTestWidget({
    required DoctorModel doctor,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: DoctorDetailsProfile(doctor: doctor),
      ),
    );
  }

  group('DoctorDetailsProfile', () {
    testWidgets('displays doctor full name', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      expect(find.text('Dr. Ahmed Mohamed'), findsOneWidget);
    });

    testWidgets('displays AppImage widget', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      expect(find.byType(AppImage), findsOneWidget);
    });

    testWidgets('passes doctor image URL to AppImage', (tester) async {
      const imageUrl = 'https://example.com/doctor.jpg';

      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(imageUrl: imageUrl),
        ),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.imageUrl, imageUrl);
    });

    testWidgets('uses circular image shape', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.shape, AppImageShape.circle);
    });

    testWidgets('uses BoxFit.cover for doctor image', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.fit, BoxFit.cover);
    });

    testWidgets('displays fallback when image URL is null', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(imageUrl: null),
        ),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.imageUrl, isNull);
      expect(appImage.fallback, isA<Image>());
    });

    testWidgets('displays doctor status badge', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      expect(find.byType(DoctorStatusBadge), findsOneWidget);
    });

    testWidgets('passes active status to DoctorStatusBadge', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(isActive: true),
        ),
      );

      final badge = tester.widget<DoctorStatusBadge>(
        find.byType(DoctorStatusBadge),
      );

      expect(badge.isActive, isTrue);
    });

    testWidgets('passes inactive status to DoctorStatusBadge', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(isActive: false),
        ),
      );

      final badge = tester.widget<DoctorStatusBadge>(
        find.byType(DoctorStatusBadge),
      );

      expect(badge.isActive, isFalse);
    });

    testWidgets('centers doctor name text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(doctor: createDoctor()),
      );

      final nameText = tester.widget<Text>(
        find.text('Dr. Ahmed Mohamed'),
      );

      expect(nameText.textAlign, TextAlign.center);
    });

    testWidgets('renders with different doctor names', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctor: createDoctor(fullName: 'Dr. Sara Ali'),
        ),
      );

      expect(find.text('Dr. Sara Ali'), findsOneWidget);
      expect(find.text('Dr. Ahmed Mohamed'), findsNothing);
    });
  });
}
