import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';

String localizeMedicalService(BuildContext context, String serviceName) {
  final translations = Translations.of(context);

  final normalized = serviceName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  final translationKey = switch (normalized) {
    'consultation' || 'medical consultation' => 'medicalConsultation',
    'follow up' || 'followup' => 'followUp',
    'checkup' || 'general checkup' || 'general examination' => 'generalCheckup',
    'dental checkup' || 'dental examination' => 'dentalCheckup',
    'cleaning' || 'dental cleaning' || 'teeth cleaning' => 'teethCleaning',
    'root canal' || 'root canal treatment' => 'rootCanalTreatment',
    'tooth extraction' || 'dental extraction' => 'toothExtraction',

    // Current Internal Medicine services
    'diagnosis and treatment of adult internal medicine conditions' =>
      'diagnosisAndTreatmentOfAdultInternalMedicineConditions',
    'chronic disease management for adults' =>
      'chronicDiseaseManagementForAdults',

    // Current Obstetrics and Gynecology services
    'antenatal care and pregnancy follow up' =>
      'antenatalCareAndPregnancyFollowUp',
    'diagnosis and treatment of obstetric and gynecological conditions' =>
      'diagnosisAndTreatmentOfObstetricAndGynecologicalConditions',
    'obstetric and gynecological ultrasound' =>
      'obstetricAndGynecologicalUltrasound',
    'postpartum care and follow up' => 'postpartumCareAndFollowUp',
    'laparoscopic gynecological procedures' =>
      'laparoscopicGynecologicalProcedures',

    // Current Pediatrics services
    'routine childhood vaccinations and growth monitoring' =>
      'routineChildhoodVaccinationsAndGrowthMonitoring',
    'diagnosis and treatment of pediatric and neonatal conditions' =>
      'diagnosisAndTreatmentOfPediatricAndNeonatalConditions',

    // Current General Surgery services
    'diagnosis and treatment of general surgical conditions' =>
      'diagnosisAndTreatmentOfGeneralSurgicalConditions',
    'laparoscopic surgical procedures' => 'laparoscopicSurgicalProcedures',

    // Current Orthopedics and Trauma services
    'diagnosis and treatment of bone and joint conditions' =>
      'diagnosisAndTreatmentOfBoneAndJointConditions',
    'fracture reduction and casting' => 'fractureReductionAndCasting',
    'surgical fracture fixation and correction' =>
      'surgicalFractureFixationAndCorrection',
    'arthroscopic evaluation and treatment of joint disorders' =>
      'arthroscopicEvaluationAndTreatmentOfJointDisorders',
    'rheumatology assessment and follow up' =>
      'rheumatologyAssessmentAndFollowUp',

    // Legacy medical services
    'acne & skin conditions' => 'acneAndSkinConditions',
    'arrhythmia' => 'arrhythmia',
    'chronic disease follow up' => 'chronicDiseaseFollowUp',
    'cornea' => 'cornea',
    'endodontics' => 'endodontics',
    'epilepsy' => 'epilepsy',
    'general cardiology' => 'generalCardiology',
    'general consultation' => 'generalConsultation',
    'general dentistry' => 'generalDentistry',
    'general dermatology' => 'generalDermatology',
    'general internal medicine' => 'generalInternalMedicine',
    'general neurology' => 'generalNeurology',
    'general ophthalmology' => 'generalOphthalmology',
    'general pediatrics' => 'generalPediatrics',
    'glaucoma' => 'glaucoma',
    'growth & development' => 'growthAndDevelopment',
    'headache' => 'headache',
    'heart failure' => 'heartFailure',
    'orthodontics' => 'orthodontics',
    'preventive checkup' => 'preventiveCheckup',
    'retina' => 'retina',

    _ => null,
  };

  if (translationKey != null) {
    return translations[translationKey] as String;
  }

  return translations[serviceName] as String? ?? serviceName;
}
