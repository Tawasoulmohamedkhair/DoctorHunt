import 'package:equatable/equatable.dart';

class DoctorServiceModel extends Equatable {
  const DoctorServiceModel({
    required this.medicalServiceId,
    required this.name,
    required this.isActive,
  });

  final String medicalServiceId;
  final String name;
  final bool isActive;

  factory DoctorServiceModel.fromJson(Map<String, dynamic> json) {
    final medicalService = json['medical_services'] as Map<String, dynamic>;

    return DoctorServiceModel(
      medicalServiceId: json['medical_service_id'] as String,
      name: medicalService['name'] as String,
      isActive: medicalService['is_active'] as bool,
    );
  }

  @override
  List<Object?> get props => [medicalServiceId, name, isActive];
}
