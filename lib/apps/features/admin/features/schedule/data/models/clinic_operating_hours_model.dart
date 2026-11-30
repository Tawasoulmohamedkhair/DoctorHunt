import 'package:equatable/equatable.dart';

class ClinicOperatingHoursModel extends Equatable {
  const ClinicOperatingHoursModel({
    required this.dayOfWeek,
    required this.shift,
    required this.startTime,
    required this.endTime,
    required this.isOpen,
  });

  final int dayOfWeek;
  final String shift;
  final String startTime;
  final String endTime;
  final bool isOpen;

  factory ClinicOperatingHoursModel.fromJson(Map<String, dynamic> json) {
    return ClinicOperatingHoursModel(
      dayOfWeek: json['day_of_week'] as int,
      shift: json['shift'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      isOpen: json['is_open'] as bool,
    );
  }

  @override
  List<Object?> get props => [dayOfWeek, shift, startTime, endTime, isOpen];
}
