// import 'package:equatable/equatable.dart';

// class ScheduleAvailabilityModel extends Equatable {
//   const ScheduleAvailabilityModel({
//     required this.id,
//     required this.scheduleId,
//     required this.doctorId,
//     required this.medicalServiceId,
//     required this.workDate,
//     required this.shift,
//     required this.startTime,
//     required this.endTime,
//     required this.slotDurationMinutes,
//   });

//   final String id;
//   final String scheduleId;
//   final String doctorId;
//   final String medicalServiceId;
//   final DateTime workDate;
//   final String shift;
//   final String startTime;
//   final String endTime;
//   final int slotDurationMinutes;

//   factory ScheduleAvailabilityModel.fromJson(Map<String, dynamic> json) {
//     return ScheduleAvailabilityModel(
//       id: json['id'] as String,
//       scheduleId: json['schedule_id'] as String,
//       doctorId: json['doctor_id'] as String,
//       medicalServiceId: json['medical_service_id'] as String,
//       workDate: DateTime.parse(json['work_date'] as String),
//       shift: json['shift'] as String,
//       startTime: json['start_time'] as String,
//       endTime: json['end_time'] as String,
//       slotDurationMinutes: json['slot_duration_minutes'] as int,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'medical_service_id': medicalServiceId,
//       'work_date': _formatDate(workDate),
//       'shift': shift,
//       'start_time': startTime,
//       'end_time': endTime,
//       'slot_duration_minutes': slotDurationMinutes,
//     };
//   }

//   String _formatDate(DateTime date) {
//     final year = date.year.toString().padLeft(4, '0');
//     final month = date.month.toString().padLeft(2, '0');
//     final day = date.day.toString().padLeft(2, '0');

//     return '$year-$month-$day';
//   }

//   @override
//   List<Object?> get props => [
//     id,
//     scheduleId,
//     doctorId,
//     medicalServiceId,
//     workDate,
//     shift,
//     startTime,
//     endTime,
//     slotDurationMinutes,
//   ];
// }


import 'package:equatable/equatable.dart';

class ScheduleAvailabilityModel extends Equatable {
  const ScheduleAvailabilityModel({
    this.id,
    this.scheduleId,
    this.doctorId,
    required this.medicalServiceId,
    required this.workDate,
    required this.shift,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
  });

  /// Database-generated identifiers.
  /// Null when creating a new draft record.
  final String? id;
  final String? scheduleId;
  final String? doctorId;

  final String medicalServiceId;
  final DateTime workDate;
  final String shift;
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;

  /// Creates a model for a new, unsaved draft availability record.
  factory ScheduleAvailabilityModel.fromDraftJson(Map<String, dynamic> json) {
    return ScheduleAvailabilityModel(
      medicalServiceId: json['medical_service_id'] as String,
      workDate: DateTime.parse(json['work_date'] as String),
      shift: json['shift'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      slotDurationMinutes: json['slot_duration_minutes'] as int,
    );
  }

  /// Parses a complete persisted availability record from Supabase.
  factory ScheduleAvailabilityModel.fromJson(Map<String, dynamic> json) {
    return ScheduleAvailabilityModel(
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

  /// Serializes only the fields expected by the draft RPC.
  /// Database-generated identifiers are intentionally excluded.
  Map<String, dynamic> toJson() {
    return {
      'medical_service_id': medicalServiceId,
      'work_date': _formatDate(workDate),
      'shift': shift,
      'start_time': startTime,
      'end_time': endTime,
      'slot_duration_minutes': slotDurationMinutes,
    };
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  @override
  List<Object?> get props => [
    id,
    scheduleId,
    doctorId,
    medicalServiceId,
    workDate,
    shift,
    startTime,
    endTime,
    slotDurationMinutes,
  ];
}
