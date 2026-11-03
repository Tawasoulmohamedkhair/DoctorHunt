import 'package:equatable/equatable.dart';

import '../../data/models/clinic_operating_hours_model.dart';
import '../../data/models/doctor_schedule_model.dart';
import '../../data/models/doctor_service_model.dart';
import '../../data/models/schedule_availability_model.dart';

enum ScheduleStatus {
  initial,
  loading,
  loaded,
  saving,
  publishing,
  success,
  failure,
}

class ScheduleState extends Equatable {
  const ScheduleState({
    this.status = ScheduleStatus.initial,
    this.selectedMonth,
    this.schedule,
    this.availability = const [],
    this.services = const [],
    this.errorMessage,
    this.operatingHours = const [],
  });

  final ScheduleStatus status;
  final DateTime? selectedMonth;
  final DoctorScheduleModel? schedule;
  final List<ScheduleAvailabilityModel> availability;
  final List<DoctorServiceModel> services;
  final String? errorMessage;
  final List<ClinicOperatingHoursModel> operatingHours;

  bool get isPublished => schedule?.isPublished ?? false;

  bool get isDraft => schedule?.isDraft ?? false;

  ScheduleState copyWith({
    ScheduleStatus? status,
    DateTime? selectedMonth,
    DoctorScheduleModel? schedule,
    List<ScheduleAvailabilityModel>? availability,
    List<DoctorServiceModel>? services,
    String? errorMessage,
    bool clearError = false,
    bool clearSchedule = false,
    List<ClinicOperatingHoursModel>? operatingHours,
  }) {
    return ScheduleState(
      status: status ?? this.status,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      schedule: clearSchedule ? null : schedule ?? this.schedule,
      availability: availability ?? this.availability,
      services: services ?? this.services,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      operatingHours: operatingHours ?? this.operatingHours,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedMonth,
    schedule,
    availability,
    services,
    errorMessage,
    operatingHours,
  ];
}
