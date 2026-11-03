import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminModel extends Mock implements AdminModel {}

void main() {
  late MockAdminModel profile;

  setUp(() {
    profile = MockAdminModel();

    when(() => profile.avatarUrl).thenReturn('https://example.com/avatar.png');
  });

  Widget buildTestWidget({
    AdminModel? profile,
    VoidCallback? onTap,
    String tapPhotoText = 'Tap to change photo',
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AdminProfileImage(
          profile: profile,
          selectedImageFile: null,
          onTap: onTap,
          tapPhotoText: tapPhotoText,
        ),
      ),
    );
  }

  group('AdminProfileImage', () {
    testWidgets('displays AppImage widget', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      expect(find.byType(AppImage), findsOneWidget);
    });

    testWidgets('displays tap photo text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(profile: profile, tapPhotoText: 'Choose profile photo'),
      );

      expect(find.text('Choose profile photo'), findsOneWidget);
    });

    testWidgets('displays photo icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      expect(find.byIcon(Icons.photo), findsOneWidget);
    });

    testWidgets('passes profile avatar URL to AppImage', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      final appImage = tester.widget<AppImage>(find.byType(AppImage));

      expect(appImage.imageUrl, 'https://example.com/avatar.png');
    });

    testWidgets('uses circular image shape', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      final appImage = tester.widget<AppImage>(find.byType(AppImage));

      expect(appImage.shape, AppImageShape.circle);
    });

    testWidgets('uses white background color', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      final appImage = tester.widget<AppImage>(find.byType(AppImage));

      expect(appImage.backgroundColor, AppColors.white);
    });

    // testWidgets('uses expected image dimensions', (tester) async {
    //   await tester.pumpWidget(buildTestWidget(profile: profile));

    //   final appImage = tester.widget<AppImage>(find.byType(AppImage));

    //   expect(appImage.width, 100);
    //   expect(appImage.height, 100);
    // });
    testWidgets('uses responsive image dimensions', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      final appImage = tester.widget<AppImage>(find.byType(AppImage));

      final context = tester.element(find.byType(AdminProfileImage));

      expect(appImage.width, context.r(100));
      expect(appImage.height, context.r(100));
    });

    testWidgets('supports null profile', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AppImage), findsOneWidget);

      final appImage = tester.widget<AppImage>(find.byType(AppImage));

      expect(appImage.imageUrl, isNull);
    });

    testWidgets('calls onTap when photo icon is tapped', (tester) async {
      var wasTapped = false;

      await tester.pumpWidget(
        buildTestWidget(
          profile: profile,
          onTap: () {
            wasTapped = true;
          },
        ),
      );

      await tester.tap(find.byIcon(Icons.photo));

      expect(wasTapped, isTrue);
    });

    testWidgets('does not throw when onTap is null', (tester) async {
      await tester.pumpWidget(buildTestWidget(profile: profile));

      await tester.tap(find.byIcon(Icons.photo));

      expect(tester.takeException(), isNull);
    });
  });
}
