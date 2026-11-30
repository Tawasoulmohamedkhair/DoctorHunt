import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> createTestContext(WidgetTester tester) async {
  late BuildContext context;

  await tester.pumpWidget(
    TranslationProvider(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );

  return context;
}

void main() {
  group('localizeMedicalService', () {
    testWidgets('translates all supported medical services', (tester) async {
      final context = await createTestContext(tester);
      final translations = Translations.of(context);

      final services = <String, String>{
        // General services
        'consultation': 'medicalConsultation',
        'medical consultation': 'medicalConsultation',
        'follow up': 'followUp',
        'followup': 'followUp',
        'checkup': 'generalCheckup',
        'general checkup': 'generalCheckup',
        'general examination': 'generalCheckup',
        'dental checkup': 'dentalCheckup',
        'dental examination': 'dentalCheckup',
        'cleaning': 'teethCleaning',
        'dental cleaning': 'teethCleaning',
        'teeth cleaning': 'teethCleaning',
        'root canal': 'rootCanalTreatment',
        'root canal treatment': 'rootCanalTreatment',
        'tooth extraction': 'toothExtraction',
        'dental extraction': 'toothExtraction',

        // Internal Medicine
        'diagnosis and treatment of adult internal medicine conditions':
            'diagnosisAndTreatmentOfAdultInternalMedicineConditions',
        'chronic disease management for adults':
            'chronicDiseaseManagementForAdults',

        // Obstetrics and Gynecology
        'antenatal care and pregnancy follow up':
            'antenatalCareAndPregnancyFollowUp',
        'diagnosis and treatment of obstetric and gynecological conditions':
            'diagnosisAndTreatmentOfObstetricAndGynecologicalConditions',
        'obstetric and gynecological ultrasound':
            'obstetricAndGynecologicalUltrasound',
        'postpartum care and follow up': 'postpartumCareAndFollowUp',
        'laparoscopic gynecological procedures':
            'laparoscopicGynecologicalProcedures',

        // Pediatrics
        'routine childhood vaccinations and growth monitoring':
            'routineChildhoodVaccinationsAndGrowthMonitoring',
        'diagnosis and treatment of pediatric and neonatal conditions':
            'diagnosisAndTreatmentOfPediatricAndNeonatalConditions',

        // General Surgery
        'diagnosis and treatment of general surgical conditions':
            'diagnosisAndTreatmentOfGeneralSurgicalConditions',
        'laparoscopic surgical procedures': 'laparoscopicSurgicalProcedures',

        // Orthopedics and Trauma
        'diagnosis and treatment of bone and joint conditions':
            'diagnosisAndTreatmentOfBoneAndJointConditions',
        'fracture reduction and casting': 'fractureReductionAndCasting',
        'surgical fracture fixation and correction':
            'surgicalFractureFixationAndCorrection',
        'arthroscopic evaluation and treatment of joint disorders':
            'arthroscopicEvaluationAndTreatmentOfJointDisorders',
        'rheumatology assessment and follow up':
            'rheumatologyAssessmentAndFollowUp',

        // Legacy medical services
        'acne & skin conditions': 'acneAndSkinConditions',
        'arrhythmia': 'arrhythmia',
        'chronic disease follow up': 'chronicDiseaseFollowUp',
        'cornea': 'cornea',
        'endodontics': 'endodontics',
        'epilepsy': 'epilepsy',
        'general cardiology': 'generalCardiology',
        'general consultation': 'generalConsultation',
        'general dentistry': 'generalDentistry',
        'general dermatology': 'generalDermatology',
        'general internal medicine': 'generalInternalMedicine',
        'general neurology': 'generalNeurology',
        'general ophthalmology': 'generalOphthalmology',
        'general pediatrics': 'generalPediatrics',
        'glaucoma': 'glaucoma',
        'growth & development': 'growthAndDevelopment',
        'headache': 'headache',
        'heart failure': 'heartFailure',
        'orthodontics': 'orthodontics',
        'preventive checkup': 'preventiveCheckup',
        'retina': 'retina',
      };

      for (final entry in services.entries) {
        expect(
          localizeMedicalService(context, entry.key),
          translations[entry.value] as String,
          reason: 'Failed to translate medical service: ${entry.key}',
        );
      }
    });

    testWidgets('ignores leading and trailing whitespace', (tester) async {
      final context = await createTestContext(tester);
      final translations = Translations.of(context);

      expect(
        localizeMedicalService(context, '  consultation  '),
        translations.medicalConsultation,
      );
    });

    testWidgets('ignores letter case', (tester) async {
      final context = await createTestContext(tester);
      final translations = Translations.of(context);

      expect(
        localizeMedicalService(context, 'CONSULTATION'),
        translations.medicalConsultation,
      );
    });

    testWidgets('normalizes underscores and hyphens', (tester) async {
      final context = await createTestContext(tester);
      final translations = Translations.of(context);

      expect(
        localizeMedicalService(context, 'medical_consultation'),
        translations.medicalConsultation,
      );

      expect(
        localizeMedicalService(context, 'follow-up'),
        translations.followUp,
      );
    });

    testWidgets('normalizes multiple spaces', (tester) async {
      final context = await createTestContext(tester);
      final translations = Translations.of(context);

      expect(
        localizeMedicalService(context, 'general   checkup'),
        translations.generalCheckup,
      );
    });

    testWidgets('returns original name for an unknown service', (tester) async {
      final context = await createTestContext(tester);
      const serviceName = 'Unknown Medical Service';

      expect(localizeMedicalService(context, serviceName), serviceName);
    });
  });
}
