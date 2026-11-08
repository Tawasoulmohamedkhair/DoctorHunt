import 'package:doctor_hunt/apps/features/common/onboarding/data/models/onboarding_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';

void main() {
  group('onboardingData', () {
    test('should contain exactly 3 onboarding items', () {
      expect(onboardingData, hasLength(3));
    });

    test('should contain the correct images', () {
      expect(onboardingData[0].image, Assets.images.onboarding1.path);
      expect(onboardingData[1].image, Assets.images.onboarding3.path);
      expect(onboardingData[2].image, Assets.images.onboarding3.path);
    });

    test('should contain the correct isRight values', () {
      expect(onboardingData[0].isRight, isFalse);
      expect(onboardingData[1].isRight, isTrue);
      expect(onboardingData[2].isRight, isFalse);
    });

    
  });
}
