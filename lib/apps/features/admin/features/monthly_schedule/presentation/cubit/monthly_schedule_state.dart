// // import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
// // import 'package:equatable/equatable.dart';

// // enum MonthlyScheduleStatus { initial, loading, success, failure }

// // class MonthlyScheduleState extends Equatable {
// //   const MonthlyScheduleState({
// //     this.status = MonthlyScheduleStatus.initial,
// //     this.selectedMonth,
// //     this.doctors = const [],
// //     this.errorMessage,
// //   });

// //   final MonthlyScheduleStatus status;
// //   final DateTime? selectedMonth;
// //   final List<MonthlyDoctorSchedule> doctors;
// //   final String? errorMessage;

// //   MonthlyScheduleState copyWith({
// //     MonthlyScheduleStatus? status,
// //     DateTime? selectedMonth,
// //     List<MonthlyDoctorSchedule>? doctors,
// //     String? errorMessage,
// //     bool clearError = false,
// //   }) {
// //     return MonthlyScheduleState(
// //       status: status ?? this.status,
// //       selectedMonth: selectedMonth ?? this.selectedMonth,
// //       doctors: doctors ?? this.doctors,
// //       errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
// //     );
// //   }

// //   @override
// //   List<Object?> get props => [status, selectedMonth, doctors, errorMessage];
// // }


// import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
// import 'package:equatable/equatable.dart';

// enum MonthlyScheduleStatus { initial, loading, success, failure }

// class MonthlyScheduleState extends Equatable {
//   const MonthlyScheduleState({
//     this.status = MonthlyScheduleStatus.initial,
//     this.selectedMonth,
//     this.doctors = const [],
//     this.errorMessage,
//   });

//   final MonthlyScheduleStatus status;
//   final DateTime? selectedMonth;
//   final List<MonthlyDoctorSchedule> doctors;
//   final String? errorMessage;

//   MonthlyScheduleState copyWith({
//     MonthlyScheduleStatus? status,
//     DateTime? selectedMonth,
//     List<MonthlyDoctorSchedule>? doctors,
//     String? errorMessage,
//     bool clearError = false,
//     bool clearDoctors = false,
//   }) {
//     return MonthlyScheduleState(
//       status: status ?? this.status,
//       selectedMonth: selectedMonth ?? this.selectedMonth,
//       doctors: clearDoctors ? const [] : doctors ?? this.doctors,
//       errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
//     );
//   }

//   @override
//   List<Object?> get props => [status, selectedMonth, doctors, errorMessage];
// }
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:equatable/equatable.dart';

enum MonthlyScheduleStatus { initial, loading, success, failure }

class MonthlyScheduleState extends Equatable {
  const MonthlyScheduleState({
    this.status = MonthlyScheduleStatus.initial,
    this.selectedMonth,
    this.doctors = const [],
    this.errorMessage,
  });

  final MonthlyScheduleStatus status;
  final DateTime? selectedMonth;
  final List<MonthlyDoctorSchedule> doctors;
  final String? errorMessage;

  MonthlyScheduleState copyWith({
    MonthlyScheduleStatus? status,
    DateTime? selectedMonth,
    List<MonthlyDoctorSchedule>? doctors,
    String? errorMessage,
    bool clearError = false,
    bool clearDoctors = false,
  }) {
    return MonthlyScheduleState(
      status: status ?? this.status,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      doctors: clearDoctors ? const [] : doctors ?? this.doctors,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, selectedMonth, doctors, errorMessage];
}
