import 'package:flutter_test/flutter_test.dart';
import 'package:doctor_hunt/apps/features/common/onboarding/data/models/onboarding_model.dart';

void main() {
  group('OnboardingModel', () {
    test('should create an instance with the correct values', () {
      // Arrange
      const image = 'assets/images/onboarding1.png';
      const isRight = true;

      // Act
      const model = OnboardingModel(image: image, isRight: isRight);

      // Assert
      expect(model.image, image);
      expect(model.isRight, isRight);
    });

    test('should support false value for isRight', () {
      // Arrange & Act
      const model = OnboardingModel(
        image: 'assets/images/onboarding2.png',
        isRight: false,
      );

      // Assert
      expect(model.isRight, isFalse);
    });
  });
}
