import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'monthly_schedule_state.dart';

class MonthlyScheduleCubit extends Cubit<MonthlyScheduleState> {
  MonthlyScheduleCubit(this._repository) : super(const MonthlyScheduleState());

  final MonthlyScheduleRepository _repository;

  int _requestId = 0;

  Future<void> loadMonth(DateTime month) async {
    final requestId = ++_requestId;
    final selectedMonth = DateTime(month.year, month.month, 1);

    emit(
      state.copyWith(
        status: MonthlyScheduleStatus.loading,
        selectedMonth: selectedMonth,
        clearError: true,
      ),
    );

    try {
      final doctors = await _repository.getMonthlySchedule(
        month: selectedMonth,
      );

      // Ignore an older request if the user changed the month meanwhile.
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: MonthlyScheduleStatus.success,
          selectedMonth: selectedMonth,
          doctors: doctors,
          clearError: true,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: MonthlyScheduleStatus.failure,
          errorMessage: 'unableToLoadMonthlySchedule',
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
    await loadMonth(state.selectedMonth ?? DateTime.now());
  }
}
