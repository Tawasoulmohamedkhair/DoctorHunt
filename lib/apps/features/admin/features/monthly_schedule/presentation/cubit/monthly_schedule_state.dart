import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:equatable/equatable.dart';

enum MonthlyScheduleStatus { initial, loading, success, failure }

class MonthlyScheduleState extends Equatable {
  const MonthlyScheduleState({
    this.status = MonthlyScheduleStatus.initial,
    this.selectedMonth,
    this.doctors = const [],
    this.errorCode,
  });

  final MonthlyScheduleStatus status;
  final DateTime? selectedMonth;
  final List<MonthlyDoctorSchedule> doctors;
  final AppErrorCode? errorCode;

  MonthlyScheduleState copyWith({
    MonthlyScheduleStatus? status,
    DateTime? selectedMonth,
    List<MonthlyDoctorSchedule>? doctors,
    AppErrorCode? errorCode,
    bool clearError = false,
    bool clearDoctors = false,
  }) {
    return MonthlyScheduleState(
      status: status ?? this.status,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      doctors: clearDoctors ? const [] : doctors ?? this.doctors,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }

  @override
  List<Object?> get props => [status, selectedMonth, doctors, errorCode];
}
