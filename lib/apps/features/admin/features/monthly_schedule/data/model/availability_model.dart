class AvailabilityModel {
  const AvailabilityModel({
    required this.id,
    required this.scheduleId,
    required this.doctorId,
    required this.medicalServiceId,
    required this.workDate,
    required this.shift,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
  });

  final String id;
  final String scheduleId;
  final String doctorId;
  final String medicalServiceId;
  final DateTime workDate;
  final String shift;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) {
    return AvailabilityModel(
      id: json['id'] as String,
      scheduleId: json['schedule_id'] as String,
      doctorId: json['doctor_id'] as String,
      medicalServiceId: json['medical_service_id'] as String,
      workDate: DateTime.parse(json['work_date'] as String),
      shift: json['shift'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      slotDurationMinutes: json['slot_duration_minutes'] as int,
    );
  }
}
