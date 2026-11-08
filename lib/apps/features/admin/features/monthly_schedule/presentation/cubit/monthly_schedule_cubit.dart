// // import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';

// // import 'monthly_schedule_state.dart';

// // class MonthlyScheduleCubit extends Cubit<MonthlyScheduleState> {
// //   MonthlyScheduleCubit(this._repository) : super(const MonthlyScheduleState());

// //   final MonthlyScheduleRepository _repository;

// //   int _requestId = 0;

// //   Future<void> loadMonth(DateTime month) async {
// //     final requestId = ++_requestId;
// //     final selectedMonth = DateTime(month.year, month.month, 1);

// //     emit(
// //       state.copyWith(
// //         status: MonthlyScheduleStatus.loading,
// //         selectedMonth: selectedMonth,
// //         clearError: true,
// //       ),
// //     );

// //     try {
// //       final doctors = await _repository.getMonthlySchedule(
// //         month: selectedMonth,
// //       );

// //       // Ignore an older request if the user changed the month meanwhile.
// //       if (isClosed || requestId != _requestId) return;

// //       emit(
// //         state.copyWith(
// //           status: MonthlyScheduleStatus.success,
// //           selectedMonth: selectedMonth,
// //           doctors: doctors,
// //           clearError: true,
// //         ),
// //       );
// //     } catch (_) {
// //       if (isClosed || requestId != _requestId) return;

// //       emit(
// //         state.copyWith(
// //           status: MonthlyScheduleStatus.failure,
// //           errorMessage: 'unableToLoadMonthlySchedule',
// //         ),
// //       );
// //     }
// //   }

// //   Future<void> previousMonth() async {
// //     final currentMonth = state.selectedMonth ?? DateTime.now();
// //     await loadMonth(DateTime(currentMonth.year, currentMonth.month - 1));
// //   }

// //   Future<void> nextMonth() async {
// //     final currentMonth = state.selectedMonth ?? DateTime.now();
// //     await loadMonth(DateTime(currentMonth.year, currentMonth.month + 1));
// //   }

// //   Future<void> retry() async {
// //     await loadMonth(state.selectedMonth ?? DateTime.now());
// //   }
// // }

// import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'monthly_schedule_state.dart';

// class MonthlyScheduleCubit extends Cubit<MonthlyScheduleState> {
//   MonthlyScheduleCubit(this._repository) : super(const MonthlyScheduleState());

//   final MonthlyScheduleRepository _repository;

//   int _requestId = 0;

//   Future<void> loadMonth(DateTime month, {bool preserveDoctors = false}) async {
//     final requestId = ++_requestId;

//     final selectedMonth = DateTime(month.year, month.month);

//     emit(
//       state.copyWith(
//         status: MonthlyScheduleStatus.loading,
//         selectedMonth: selectedMonth,
//         clearError: true,
//         clearDoctors: !preserveDoctors,
//       ),
//     );

//     try {
//       final doctors = await _repository.getMonthlySchedule(
//         month: selectedMonth,
//       );

//       // Ignore stale requests when another month is requested.
//       if (isClosed || requestId != _requestId) return;

//       emit(
//         state.copyWith(
//           status: MonthlyScheduleStatus.success,
//           selectedMonth: selectedMonth,
//           doctors: doctors,
//           clearError: true,
//         ),
//       );
//     } catch (_) {
//       if (isClosed || requestId != _requestId) return;

//       emit(
//         state.copyWith(
//           status: MonthlyScheduleStatus.failure,
//           errorMessage: 'unableToLoadMonthlySchedule',
//         ),
//       );
//     }
//   }

//   Future<void> previousMonth() async {
//     final currentMonth = state.selectedMonth ?? DateTime.now();

//     await loadMonth(DateTime(currentMonth.year, currentMonth.month - 1));
//   }

//   Future<void> nextMonth() async {
//     final currentMonth = state.selectedMonth ?? DateTime.now();

//     await loadMonth(DateTime(currentMonth.year, currentMonth.month + 1));
//   }

//   Future<void> retry() async {
//     await loadMonth(
//       state.selectedMonth ?? DateTime.now(),
//       preserveDoctors: true,
//     );
//   }
// }
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'monthly_schedule_state.dart';

class MonthlyScheduleCubit extends Cubit<MonthlyScheduleState> {
  MonthlyScheduleCubit(this._repository) : super(const MonthlyScheduleState());

  final MonthlyScheduleRepository _repository;

  int _requestId = 0;

  Future<void> loadMonth(DateTime month, {bool preserveDoctors = false}) async {
    final requestId = ++_requestId;

    final selectedMonth = DateTime(month.year, month.month, 1);

    emit(
      state.copyWith(
        status: MonthlyScheduleStatus.loading,
        selectedMonth: selectedMonth,
        clearError: true,
        clearDoctors: !preserveDoctors,
      ),
    );

    final result = await _repository.getMonthlySchedule(month: selectedMonth);

    if (isClosed || requestId != _requestId) return;

    switch (result) {
      case AppSuccess<List<MonthlyDoctorSchedule>>(:final value):
        emit(
          state.copyWith(
            status: MonthlyScheduleStatus.success,
            selectedMonth: selectedMonth,
            doctors: value,
            clearError: true,
          ),
        );

      case AppError<List<MonthlyDoctorSchedule>>(:final failure):
        failure.logDiagnostic('Load monthly doctor schedule');

        emit(
          state.copyWith(
            status: MonthlyScheduleStatus.failure,
            errorMessage: failure.cause.toString(),
          ),
        );
    }
  }

  Future<void> previousMonth() async {
    final currentMonth = state.selectedMonth ?? DateTime.now();

    await loadMonth(DateTime(currentMonth.year, currentMonth.month - 1));
  }

  Future<void> nextMonth() async {
    final currentMonth = state.selectedMonth ?? DateTime.now();

    await loadMonth(DateTime(currentMonth.year, currentMonth.month + 1));
  }

  Future<void> retry() async {
    await loadMonth(
      state.selectedMonth ?? DateTime.now(),
      preserveDoctors: true,
    );
  }
}
