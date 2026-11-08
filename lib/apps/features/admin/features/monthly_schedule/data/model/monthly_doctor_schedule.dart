// class MonthlyDoctorSchedule {
//   const MonthlyDoctorSchedule({
//     required this.doctorId,
//     required this.doctorName,
//     required this.isActive,
//     required this.scheduleId,
//     required this.scheduleStatus,
//     required this.scheduleVersion,
//     required this.availability,
//   });

//   final String doctorId;
//   final String doctorName;
//   final bool isActive;

//   final String? scheduleId;
//   final String? scheduleStatus;
//   final int? scheduleVersion;

//   final List<Map<String, dynamic>> availability;

//   bool get hasSchedule => scheduleId != null;

//   bool get isPublished => scheduleStatus == 'published';

//   bool get isDraft => scheduleStatus == 'draft';

//   int get availabilityCount => availability.length;
// }
import 'availability_model.dart';

class MonthlyDoctorSchedule {
  const MonthlyDoctorSchedule({
    required this.doctorId,
    required this.doctorName,
    required this.isActive,
    required this.scheduleId,
    required this.scheduleStatus,
    required this.scheduleVersion,
    required this.availability,
  });

  final String doctorId;
  final String doctorName;
  final bool isActive;

  final String? scheduleId;
  final String? scheduleStatus;
  final int? scheduleVersion;

  final List<AvailabilityModel> availability;

  bool get hasSchedule => scheduleId != null;

  bool get isPublished => scheduleStatus == 'published';

  bool get isDraft => scheduleStatus == 'draft';

  int get availabilityCount => availability.length;
}
