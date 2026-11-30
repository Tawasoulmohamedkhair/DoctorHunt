import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/admin_appointment_details_cubit.dart';
import '../cubit/admin_appointment_details_state.dart';
import '../widgets/appointment_details_content.dart';

class AdminAppointmentDetailsScreen extends StatelessWidget {
  const AdminAppointmentDetailsScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.appointmentDetails)),
      body:
          BlocBuilder<
            AdminAppointmentDetailsCubit,
            AdminAppointmentDetailsState
          >(
            builder: (context, state) {
              if (state is AdminAppointmentDetailsInitial ||
                  state is AdminAppointmentDetailsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AdminAppointmentDetailsError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(state.message, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context
                                .read<AdminAppointmentDetailsCubit>()
                                .loadAppointment(appointmentId);
                          },
                          child: Text(t.retry),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is AdminAppointmentDetailsLoaded) {
                return AppointmentDetailsContent(
                  appointment: state.appointment,
                );
              }

              if (state is AdminAppointmentDetailsActionLoading) {
                return AppointmentDetailsContent(
                  appointment: state.appointment,
                );
              }

              return const SizedBox.shrink();
            },
          ),
    );
  }
}
