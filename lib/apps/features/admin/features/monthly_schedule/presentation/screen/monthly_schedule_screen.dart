import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_widget.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MonthlyScheduleScreen extends StatelessWidget {
  const MonthlyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.monthlySchedule)),
      body: BlocBuilder<MonthlyScheduleCubit, MonthlyScheduleState>(
        builder: (context, state) {
          final cubit = context.read<MonthlyScheduleCubit>();

          return MonthlyScheduleContent(
            month: state.selectedMonth ?? DateTime.now(),
            doctors: state.doctors,
            isLoading:
                state.status == MonthlyScheduleStatus.initial ||
                state.status == MonthlyScheduleStatus.loading,
            hasError: state.status == MonthlyScheduleStatus.failure,
            errorMessage: state.errorMessage,
            onPreviousMonth: cubit.previousMonth,
            onNextMonth: cubit.nextMonth,
            onRetry: cubit.retry,
          );
        },
      ),
    );
  }
}
