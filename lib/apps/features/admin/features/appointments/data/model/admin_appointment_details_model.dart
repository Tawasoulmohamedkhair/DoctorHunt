import 'package:equatable/equatable.dart';

class AdminAppointmentDetailsModel extends Equatable {
  final String id;
  final String status;
  final String? appointmentTime;
  final num? feeAtBooking;
  final PatientDetailsModel patient;
  final DoctorDetailsModel doctor;
  final AppointmentAvailabilityModel availability;
  final String? serviceName;

  const AdminAppointmentDetailsModel({
    required this.id,
    required this.status,
    this.appointmentTime,
    this.feeAtBooking,
    required this.patient,
    required this.doctor,
    required this.availability,
    this.serviceName,
  });

  factory AdminAppointmentDetailsModel.fromJson(Map<String, dynamic> json) {
    final patients = _asMap(json['patients']);
    final patientUser = _asMap(patients['users']);

    final availabilityJson = _asMap(json['doctor_availability']);

    final doctorJson = _asMap(availabilityJson['doctors']);

    final specialtyJson = _asMap(doctorJson['specialties']);

    final serviceJson = _asMap(availabilityJson['medical_services']);

    return AdminAppointmentDetailsModel(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      appointmentTime: json['appointment_time']?.toString(),
      feeAtBooking: json['fee_at_booking'] as num?,
      patient: PatientDetailsModel(
        fullName: patientUser['full_name']?.toString() ?? '',
        email: patientUser['email']?.toString() ?? '',
        phone: patientUser['phone']?.toString() ?? '',
        avatarUrl: patientUser['avatar_url']?.toString(),
      ),
      doctor: DoctorDetailsModel(
        fullName: doctorJson['full_name']?.toString() ?? '',
        imageUrl: doctorJson['image_url']?.toString(),
        specialtyName: specialtyJson['name']?.toString() ?? '',
      ),
      availability: AppointmentAvailabilityModel(
        workDate: availabilityJson['work_date']?.toString(),
        shift: availabilityJson['shift']?.toString(),
        startTime: availabilityJson['start_time']?.toString(),
        endTime: availabilityJson['end_time']?.toString(),
      ),
      serviceName: serviceJson['name']?.toString(),
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    if (value is List && value.isNotEmpty && value.first is Map) {
      return Map<String, dynamic>.from(value.first as Map);
    }

    return {};
  }

  @override
  List<Object?> get props => [
    id,
    status,
    appointmentTime,
    feeAtBooking,
    patient,
    doctor,
    availability,
    serviceName,
  ];
}

class PatientDetailsModel extends Equatable {
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;

  const PatientDetailsModel({
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [fullName, email, phone, avatarUrl];
}

class DoctorDetailsModel extends Equatable {
  final String fullName;
  final String? imageUrl;
  final String specialtyName;

  const DoctorDetailsModel({
    required this.fullName,
    this.imageUrl,
    required this.specialtyName,
  });

  @override
  List<Object?> get props => [fullName, imageUrl, specialtyName];
}

class AppointmentAvailabilityModel extends Equatable {
  final String? workDate;
  final String? shift;
  final String? startTime;
  final String? endTime;

  const AppointmentAvailabilityModel({
    this.workDate,
    this.shift,
    this.startTime,
    this.endTime,
  });

  @override
  List<Object?> get props => [workDate, shift, startTime, endTime];
}
