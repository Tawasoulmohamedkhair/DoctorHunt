import 'package:doctor_hunt/apps/features/common/onboarding/presentation/widgets/onbarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_hunt/apps/features/common/onboarding/data/models/onboarding_model.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';

void main() {
  setUp(() {
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  Widget createTestWidget({
    int index = 0,
    bool isRight = false,
    String? image,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: OnboardingPage(
            item: OnboardingModel(
              image: image ?? Assets.images.onboarding1.path,
              isRight: isRight,
            ),
            index: index,
            isRight: isRight,
          ),
        ),
      ),
    );
  }

  group('OnboardingPage', () {
    testWidgets('should display the correct title and description', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Find Trusted Doctors'), findsOneWidget);
      expect(
        find.text(
          'Discover trusted doctors and healthcare specialists near you, all in one place.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should display the correct content for each page', (
      tester,
    ) async {
      final pages = [
        (
          title: 'Find Trusted Doctors',
          description:
              'Discover trusted doctors and healthcare specialists near you, all in one place.',
        ),
        (
          title: 'Choose Best Doctors',
          description:
              'Explore doctor profiles, check their specialties, and choose the right doctor for your needs.',
        ),
        (
          title: 'Easy Appointments',
          description:
              'Book your appointment easily and choose a date and time that works best for you.',
        ),
      ];

      for (var i = 0; i < pages.length; i++) {
        await tester.pumpWidget(createTestWidget(index: i));

        expect(find.text(pages[i].title), findsOneWidget);
        expect(find.text(pages[i].description), findsOneWidget);
      }
    });

    testWidgets('should display the correct onboarding image', (tester) async {
      const imagePath = 'assets/images/onboarding1.png';

      await tester.pumpWidget(createTestWidget(image: imagePath));

      final imageContainer = tester.widget<Container>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).image != null,
        ),
      );

      final decoration = imageContainer.decoration as BoxDecoration;

      expect((decoration.image!.image as AssetImage).assetName, imagePath);
    });

    testWidgets('should center title and description text', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final title = tester.widget<Text>(find.text('Find Trusted Doctors'));

      final description = tester.widget<Text>(
        find.text(
          'Discover trusted doctors and healthcare specialists near you, all in one place.',
        ),
      );

      expect(title.textAlign, TextAlign.center);
      expect(description.textAlign, TextAlign.center);
    });

    testWidgets(
      'should position the ellipse on the left when isRight is false',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(isRight: false));

        final positioned = tester.widget<Positioned>(find.byType(Positioned));

        expect(positioned.left, -70);
        expect(positioned.right, isNull);
      },
    );

    testWidgets(
      'should position the ellipse on the right when isRight is true',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(isRight: true));

        final positioned = tester.widget<Positioned>(find.byType(Positioned));

        expect(positioned.left, isNull);
        expect(positioned.right, -70);
      },
    );

    testWidgets('should not overflow on a small screen', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget());

      expect(tester.takeException(), isNull);
    });
  });
}
