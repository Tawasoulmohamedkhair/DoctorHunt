
import 'dart:io';

import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widget/doctor_image_picker.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late bool onTapCalled;

  setUp(() {
    onTapCalled = false;
  });

  Widget buildTestWidget({
    File? selectedImageFile,
    String? imageUrl,
    VoidCallback? onTap,
    bool isCreateMode = false,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: DoctorImagePicker(
              selectedImageFile: selectedImageFile,
              imageUrl: imageUrl,
              onTap: onTap ?? () => onTapCalled = true,
              isCreateMode: isCreateMode,
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorImagePicker', () {
    testWidgets('displays AppImage', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AppImage), findsOneWidget);
    });

    testWidgets('uses circular image shape', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.shape, AppImageShape.circle);
    });

    testWidgets('uses BoxFit.cover for the image', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.fit, BoxFit.cover);
    });

    testWidgets('passes image URL to AppImage', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          imageUrl: 'https://example.com/doctor.png',
        ),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.imageUrl, 'https://example.com/doctor.png');
    });

    testWidgets('passes selected image file to AppImage', (
      tester,
    ) async {
      final imageFile = File('test/assets/doctor.png');

      await tester.pumpWidget(
        buildTestWidget(selectedImageFile: imageFile),
      );

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.imageFile, imageFile);
    });

    testWidgets('disables loading indicator in AppImage', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final appImage = tester.widget<AppImage>(
        find.byType(AppImage),
      );

      expect(appImage.showLoadingIndicator, isFalse);
    });

    testWidgets('displays edit icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.edit), findsOneWidget);
    });

    testWidgets('displays photo icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.photo_outlined), findsOneWidget);
    });

    testWidgets('uses success color for photo icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final photoIcon = tester.widget<Icon>(
        find.byIcon(Icons.photo_outlined),
      );

      expect(photoIcon.color, AppColors.success);
    });

    testWidgets('displays create mode translated label', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isCreateMode: true),
      );

      final context = tester.element(
        find.byType(DoctorImagePicker),
      );
      final t = Translations.of(context);

      expect(find.text(t.tapPhotoToAdd), findsOneWidget);
    });

    testWidgets('displays edit mode translated label', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isCreateMode: false),
      );

      final context = tester.element(
        find.byType(DoctorImagePicker),
      );
      final t = Translations.of(context);

      expect(find.text(t.tapphoto), findsOneWidget);
    });

  
testWidgets('calls onTap when picker is tapped', (tester) async {
  await tester.pumpWidget(buildTestWidget());

  await tester.tap(find.byIcon(Icons.photo_outlined));
  await tester.pump();

  expect(onTapCalled, isTrue);
});


   testWidgets('does not throw when onTap is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: TranslationProvider(
            child: Scaffold(body: const DoctorImagePicker()),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.photo_outlined));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('does not throw when onTap is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: TranslationProvider(
            child: Builder(
              builder: (context) => const Scaffold(
                body: DoctorImagePicker(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DoctorImagePicker));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
